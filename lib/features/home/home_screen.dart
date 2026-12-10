import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import '../../shared/widgets/wirra_live_chat_button.dart';
import '../../shared/widgets/scroll_to_top_button.dart';
import '../../shared/widgets/searchable_dropdown_field.dart';
import '../auth/auth_controller.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';
import '../dashboard/role_router.dart';
import '../locations/locations_repository.dart';
import '../locations/locations_screen.dart';
import '../locations/models.dart';
import '../search/find_professionals_screen.dart';
import '../services/models.dart';
import '../services/services_repository.dart';
import '../services/services_screen.dart';
import '../services/subcategories_screen.dart';

/// The app's public landing screen — mirrors the website's logged-out "/"
/// homepage (src/app/page.tsx): a top bar (menu + logo + auth CTA), the
/// navy->orange hero with headline/search bar, a trust strip, a Popular
/// Service Categories grid, and a closing CTA band. Shown first regardless
/// of auth status (see main.dart's _RootGate), exactly like the website
/// keeps "/" reachable for logged-in visitors too — just swapping the CTA
/// to "Go to Dashboard" (AnimatedBuilder below reacts to AuthController so
/// this updates immediately after login/logout without needing a rebuild
/// from outside).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TaxonomyMainCategory> _categories = [];
  List<LocationCounty> _counties = [];

  TaxonomyMainCategory? _searchCategory;
  LocationCounty? _searchCounty;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final categories = await ServicesRepository.instance.getTaxonomyTree();
      if (mounted) setState(() => _categories = categories);
    } catch (_) {}
    try {
      final counties = await LocationsRepository.instance.getLocationTree();
      if (mounted) setState(() => _counties = counties);
    } catch (_) {}
  }

  List<TaxonomyProfession> get _professionsInSearchCategory {
    if (_searchCategory == null) return const [];
    return _searchCategory!.subcategories.expand((s) => s.professions).toList();
  }

  void _runSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FindProfessionalsScreen(
          initialCategoryId: _professionsInSearchCategory.isNotEmpty ? _professionsInSearchCategory.first.id : null,
          initialCategoryName: _professionsInSearchCategory.isNotEmpty ? _professionsInSearchCategory.first.name : null,
          initialCountyId: _searchCounty?.id,
          initialCountyName: _searchCounty?.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AuthController.instance,
      builder: (context, _) {
        final isLoggedIn = AuthController.instance.status == AuthStatus.authenticated;
        return Stack(
          children: [
            Scaffold(
              drawer: _HomeDrawer(isLoggedIn: isLoggedIn),
              appBar: AppBar(
                title: Image.asset('assets/logo.png', height: 28),
                centerTitle: false,
                actions: [
                  if (isLoggedIn)
                    TextButton(
                      onPressed: () => goToDashboard(context),
                      child: const Text('Dashboard'),
                    )
                  else ...[
                    TextButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen())),
                      child: const Text('Login'),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: WirraButton(
                        label: 'Register',
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                      ),
                    ),
                  ],
                ],
              ),
              body: RefreshIndicator(
                onRefresh: _load,
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  child: ListView(
                  controller: _scrollController,
                  padding: EdgeInsets.zero,
                  children: [
                    _Hero(
                      isLoggedIn: isLoggedIn,
                      categories: _categories,
                      counties: _counties,
                      searchCategory: _searchCategory,
                      searchCounty: _searchCounty,
                      onCategoryChanged: (c) => setState(() => _searchCategory = c),
                      onCountyChanged: (c) => setState(() => _searchCounty = c),
                      onSearch: _runSearch,
                    ),
                    const _TrustStrip(),
                    _CategoriesSection(categories: _categories),
                    const _ClosingCta(),
                  ],
                  ),
                ),
              ),
            ),
            Positioned(bottom: 84, right: 16, child: ScrollToTopButton(controller: _scrollController)),
            const Positioned(bottom: 16, right: 16, child: WirraLiveChatButton()),
          ],
        );
      },
    );
  }
}

class _HomeDrawer extends StatelessWidget {
  final bool isLoggedIn;
  const _HomeDrawer({required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Image.asset('assets/logo.png', height: 32),
            ),
            ListTile(
              leading: const Icon(LucideIcons.briefcase),
              title: const Text('Browse Services'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ServicesScreen()));
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.mapPin),
              title: const Text('Browse Locations'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LocationsScreen()));
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.search),
              title: const Text('Find Professionals'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FindProfessionalsScreen()));
              },
            ),
            const Divider(),
            if (isLoggedIn) ...[
              ListTile(
                leading: const Icon(LucideIcons.layoutDashboard),
                title: const Text('Dashboard'),
                onTap: () {
                  Navigator.of(context).pop();
                  goToDashboard(context);
                },
              ),
              ListTile(
                leading: const Icon(LucideIcons.logOut),
                title: const Text('Log out'),
                onTap: () {
                  Navigator.of(context).pop();
                  logoutToHome(context);
                },
              ),
            ] else ...[
              ListTile(
                leading: const Icon(LucideIcons.logIn),
                title: const Text('Login'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
                },
              ),
              ListTile(
                leading: const Icon(LucideIcons.userPlus),
                title: const Text('Register'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen()));
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final bool isLoggedIn;
  final List<TaxonomyMainCategory> categories;
  final List<LocationCounty> counties;
  final TaxonomyMainCategory? searchCategory;
  final LocationCounty? searchCounty;
  final ValueChanged<TaxonomyMainCategory?> onCategoryChanged;
  final ValueChanged<LocationCounty?> onCountyChanged;
  final VoidCallback onSearch;

  const _Hero({
    required this.isLoggedIn,
    required this.categories,
    required this.counties,
    required this.searchCategory,
    required this.searchCounty,
    required this.onCategoryChanged,
    required this.onCountyChanged,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: WirraColors.heroGradient),
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(999)),
            child: Text(
              "Kenya's Professional Services Marketplace",
              style: TextStyle(color: WirraColors.gold, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                height: 1.15,
                color: Colors.white,
              ),
              children: [
                const TextSpan(text: 'Find Trusted Professionals '),
                TextSpan(text: 'Near You.', style: TextStyle(color: WirraColors.gold)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Connect with verified plumbers, electricians, carpenters, mechanics, '
            'masons, painters and other skilled professionals near you.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: isLoggedIn
                ? [WirraButton(label: 'Go to Dashboard', onPressed: () => goToDashboard(context))]
                : [
                    WirraButton(
                      label: 'Register',
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    ),
                    WirraButton(
                      label: 'Login',
                      variant: WirraButtonVariant.outline,
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen())),
                    ),
                  ],
          ),
          const SizedBox(height: 28),
          WirraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SearchableDropdownField<TaxonomyMainCategory>(
                  label: 'Any service category',
                  initialValue: searchCategory,
                  items: categories,
                  itemLabel: (c) => c.name,
                  onChanged: onCategoryChanged,
                ),
                const SizedBox(height: 12),
                SearchableDropdownField<LocationCounty>(
                  label: 'Any location',
                  initialValue: searchCounty,
                  items: counties,
                  itemLabel: (c) => c.name,
                  onChanged: onCountyChanged,
                ),
                const SizedBox(height: 12),
                WirraButton(label: 'Search', icon: LucideIcons.search, expand: true, onPressed: onSearch),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustStrip extends StatelessWidget {
  const _TrustStrip();

  @override
  Widget build(BuildContext context) {
    const items = [
      (LucideIcons.shieldCheck, 'Verified, credentialed professionals'),
      (LucideIcons.zap, 'GPS-powered nearby discovery'),
      (LucideIcons.users, 'Compare quotes before you hire'),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.black.withValues(alpha: 0.05)))),
      child: Column(
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(item.$1, color: WirraColors.orange, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.$2,
                        style: TextStyle(fontWeight: FontWeight.w500, color: WirraColors.navyAlpha(0.7)),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _CategoriesSection extends StatelessWidget {
  final List<TaxonomyMainCategory> categories;
  const _CategoriesSection({required this.categories});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Popular Service Categories', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('Browse the full directory — no account needed.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          if (categories.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: CircularProgressIndicator()))
          else
            ...categories.map(
              (category) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: WirraCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SubcategoriesScreen(mainCategory: category)),
                  ),
                  child: Row(
                    children: [
                      Icon(LucideIcons.briefcase, size: 18, color: WirraColors.orange),
                      const SizedBox(width: 12),
                      Expanded(child: Text(category.name, style: Theme.of(context).textTheme.titleMedium)),
                      const Icon(LucideIcons.chevronRight, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ServicesScreen())),
              icon: const Icon(LucideIcons.arrowRight, size: 14),
              label: const Text('Explore All Services'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClosingCta extends StatelessWidget {
  const _ClosingCta();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        decoration: BoxDecoration(gradient: WirraColors.heroGradient, borderRadius: BorderRadius.circular(24)),
        child: Column(
          children: [
            Text(
              'Ready to get started with WIRRA?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(
              "Whether you need a job done or you're a skilled professional looking for work, WIRRA connects you fast.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                WirraButton(
                  label: 'I need a professional',
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const RegisterScreen(initialRole: 'CUSTOMER'))),
                ),
                WirraButton(
                  label: 'I am a professional',
                  variant: WirraButtonVariant.outline,
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const RegisterScreen(initialRole: 'PROFESSIONAL'))),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
