enum AppRoute {
  onboarding('/onboarding'),
  landing('/'),
  home('/home'),
  about('/about'),
  recipes('/recipes'),
  educationalContent('/educational-content'),
  support('/support'),
  stats('/stats'),
  privacyPolity('/privacy-policy'),
  dailyFoodLogHistory('/daily-food-log-history'),
  demoCalculator('/demo-calculator');

  const AppRoute(this.path);

  final String path;
}
