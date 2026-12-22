class RoleType {
  final String roleName;
  final String roleUUID;

  RoleType({required this.roleName, required this.roleUUID});

  factory RoleType.fromJson(Map<String, dynamic> json) => RoleType(
    roleName: json['roleName'],
    roleUUID: json['roleUUID'],
  );
}