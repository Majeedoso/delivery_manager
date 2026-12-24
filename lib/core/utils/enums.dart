enum RequestState { initial, loading, loaded, error }

/// What an account is. [store] is a shop's, in the accounts' list alone: to
/// the server its role is `restaurant`, of the type `store`.
enum UserRole { customer, restaurant, store, driver, manager, operator }

extension UserRoleExtension on UserRole {
  /// Get the role name as a string
  String get roleName => toString().split('.').last;
}
