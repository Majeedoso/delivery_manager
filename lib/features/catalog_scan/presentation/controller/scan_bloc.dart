import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_scan_repository.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Scan mode (the owner's plan, 2027-01-02): a product in front of the camera,
/// what the person says of it, then the next one. Everything is written on the
/// phone at once, with or without internet.
class ScanBloc extends Bloc<ScanEvent, ScanState> {
  final BaseCatalogScanRepository repository;

  /// Sends what was just written on the phone.
  final void Function() send;

  ScanBloc({required this.repository, required this.send})
    : super(const ScanState()) {
    // One after the other: a second tap finds its card answered
    on<ScanEvent>(
      _onEvent,
      transformer: (events, run) => events.asyncExpand(run),
    );
  }

  Future<void> _onEvent(ScanEvent event, Emitter<ScanState> emit) async {
    // Told again if it happens again
    if (state.hasFailed || state.twin != null) emit(state.copyWith());
    try {
      await _run(event, emit);
    } catch (_) {
      emit(state.copyWith(hasFailed: true));
    }
  }

  Future<void> _run(ScanEvent event, Emitter<ScanState> emit) async {
    final card = state.card;
    switch (event) {
      case OpenScanEvent():
        emit(state.copyWith(desk: await repository.open()));
      case CodeReadEvent(:final barcode):
        final found = await repository.scan(barcode);
        emit(state.copyWith(card: () => ScanCard(barcode, found)));
        // (the visit counts it)
        emit(state.copyWith(desk: await repository.open()));
      case CloseCardEvent():
        emit(state.copyWith(card: () => null));
      case ConfirmProductEvent(:final categoryId, :final takesPhoto):
        if (card?.found.product case final product?) {
          await _keep(
            CatalogDraft.of(product, storeCategoryId: categoryId),
            emit,
            takesPhoto: takesPhoto || _hasNoPhoto(card!),
          );
        }
      case FinishLaterEvent():
        if (card != null) {
          const status = ProductStatus.toFinish;
          await _keep(
            switch (card.found.product) {
              null => CatalogDraft(
                status: status,
                name: '',
                unit: SaleUnit.piece,
                barcode: card.barcode,
              ),
              final product => CatalogDraft.of(product, status: status),
            },
            emit,
            takesPhoto: _hasNoPhoto(card),
          );
        }
      case SaveDraftEvent(:final draft, :final isAnother):
        final twin = draft.shown == null && !isAnother
            ? await repository.twinOf(draft)
            : null;
        twin == null
            ? await _keep(draft, emit, takesPhoto: false)
            : emit(state.copyWith(twin: twin));
      case PhotoTakenEvent(:final photo):
        if (state.photoOf case final uuid?) {
          emit(state.copyWith(photoOf: () => null));
          try {
            await repository.addPhoto(uuid, photo);
          } finally {
            send();
          }
          emit(state.copyWith(desk: await repository.open()));
        }
      case SaveVisitEvent(:final visit):
        await repository.saveVisit(visit);
        send();
        emit(state.copyWith(desk: await repository.open()));
    }
  }

  /// Neither on the server nor on this phone.
  static bool _hasNoPhoto(ScanCard card) =>
      card.found.product?.imageUrl == null && card.found.photo == null;

  Future<void> _keep(
    CatalogDraft draft,
    Emitter<ScanState> emit, {
    required bool takesPhoto,
  }) async {
    final uuid = await repository.keep(draft, awaitsPhoto: takesPhoto);
    final label = productLabel(draft.name, draft.brand, draft.size);
    emit(
      state.copyWith(
        card: () => null,
        photoOf: () => takesPhoto ? uuid : null,
        kept: KeptCheck(
          uuid: uuid,
          label: label.isEmpty ? draft.barcode : label,
        ),
        categoryId: draft.storeCategoryId,
      ),
    );
    if (!takesPhoto) send();
    emit(state.copyWith(desk: await repository.open()));
  }
}
