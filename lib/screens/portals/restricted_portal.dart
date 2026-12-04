/// UI destination only, never a role or authorization decision.
enum RestrictedPortal {
  team('/login/team'),
  cyberCell('/login/cyber-cell');

  const RestrictedPortal(this.routeName);
  final String routeName;
}
