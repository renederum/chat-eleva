---
name: flutter-beautiful-ui
description: Build beautiful, polished UIs in Flutter following modern best practices — theming, layout, animation, responsiveness, and state-driven design.
license: MIT
metadata:
  author: community
  version: "1.0"
---

# Flutter Beautiful UI

A skill for creating visually polished, well-structured Flutter UIs. This covers design principles, widget composition, theming, responsiveness, animation, and performance.

---

## Design Principles

### 1. Composition over Configuration
Build small, reusable widgets and compose them. Avoid giant build methods.

**Good:**
```dart
return Column(
  children: [
    AppHeader(user: user),
    StatsGrid(stats: stats),
    RecentActivityList(activities: activities),
  ],
);
```

**Avoid:**
```dart
return Column(
  children: [
    // 50 lines of inline widgets
  ],
);
```

### 2. Constrain and Align
Use `ConstrainedBox`, `SizedBox`, `FractionallySizedBox`, `Flexible`, and `Expanded` to control layout. Avoid hardcoding pixel values everywhere — prefer `EdgeInsets.symmetric`, `Spacer`, and layout ratios.

### 3. Embrace Whitespace
Generous spacing makes UI feel premium. Use consistent gaps:
- `SizedBox(height: 4, 8, 12, 16, 24, 32)` as a spacing scale
- `EdgeInsets.all(16)` for card padding
- `mainAxisAlignment: MainAxisAlignment.spaceEvenly` for even distribution

---

## Theming

### Centralized Theme
Define a single `ThemeData` in `MaterialApp.theme` or `ThemeData.from` using `ColorScheme.fromSeed` for Material 3.

```dart
MaterialApp(
  theme: ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: Brightness.light,
    ),
  ),
);
```

### Custom Theme Extensions
For brand-specific styles, use `ThemeExtension`:

```dart
class AppColors extends ThemeExtension<AppColors> {
  final Color brandSurface;
  final Color brandAccent;

  // required fields, lerp, copyWith
}
```

Then access: `Theme.of(context).extension<AppColors>()`

### Typography
Define a `TextTheme` with your type scale. Use `GoogleFonts` for custom fonts but subset them to avoid large bundles.

```dart
textTheme: GoogleFonts.interTextTheme(
  ThemeData.light().textTheme,
).copyWith(
  headlineLarge: TextStyle(fontWeight: FontWeight.w700),
);
```

---

## Layout Patterns

### Responsive Layout
Use `LayoutBuilder` or `MediaQuery` to adapt to screen size. Define breakpoints.

```dart
LayoutBuilder(builder: (context, constraints) {
  if (constraints.maxWidth > 900) return WideLayout();
  if (constraints.maxWidth > 600) return MediumLayout();
  return NarrowLayout();
});
```

Standard breakpoints: `< 600` (phone), `600–900` (tablet), `> 900` (desktop).

### Adaptive Widgets
Prefer `ListTile`, `Card`, `NavigationBar` (mobile) vs `NavigationRail` (desktop). Use `Scaffold` with `adaptive:` parameters where available.

### Safe Area
Always account for notches and system bars:

```dart
Padding(
  padding: EdgeInsets.fromViewPadding(
    View.of(context).padding,
  ),
)
// or simply use SafeArea
```

### Scrollable Content
Use `CustomScrollView` with `Sliver*` widgets for complex scrollable layouts:

```dart
CustomScrollView(
  slivers: [
    SliverAppBar(...),
    SliverToBoxAdapter(child: ...),
    SliverGrid(...),
    SliverList(...),
  ],
);
```

---

## State-Driven UI

### Leave Widgets Stateless When Possible
Only use `StatefulWidget` when you need local ephemeral state. Pass data down and callbacks up.

### Preferred State Management Approaches
- **Riverpod** — Most ergonomic for modern Flutter; testable, compile-safe
- **BLoC** — Good for complex event-driven flows
- **ValueNotifier / ChangeNotifier + ListenableBuilder** — Minimal dependency, fine for small projects

### Pattern: Data + Builder
```dart
final countProvider = StateProvider<int>((ref) => 0);

class CounterWidget extends ConsumerWidget {
  Widget build(context, ref) {
    final count = ref.watch(countProvider);
    return Text('$count');
  }
}
```

### Avoid setState Cascades
If `setState` triggers rebuilds of large widget subtrees, extract the changing part into its own widget or use `Selector` / `Consumer`.

---

## Animation

### Implicit Animations (Easy, Preferred)
Use `AnimatedContainer`, `AnimatedOpacity`, `AnimatedPadding`, `AnimatedSwitcher`, `TweenAnimationBuilder` for simple transitions.

```dart
AnimatedContainer(
  duration: Duration(milliseconds: 300),
  curve: Curves.easeInOut,
  color: isActive ? Colors.blue : Colors.grey,
  width: isActive ? 200 : 100,
);
```

### Explicit Animations
Use `AnimationController` + `AnimatedBuilder` for custom animations. Always `dispose` controllers.

```dart
class FadeInWidget extends StatefulWidget {
  State<FadeInWidget> createState() => _FadeInWidgetState();
}

class _FadeInWidgetState extends State<FadeInWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 600),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget build(context) {
    return FadeTransition(opacity: _animation, child: child);
  }
}
```

### Staggered Animations
Use `Interval` to chain animations:

```dart
final animation1 = CurvedAnimation(
  parent: controller,
  curve: Interval(0.0, 0.5, curve: Curves.easeOut),
);
final animation2 = CurvedAnimation(
  parent: controller,
  curve: Interval(0.5, 1.0, curve: Curves.easeOut),
);
```

### Page Transitions
Define custom route transitions in `onGenerateRoute`:

```dart
MaterialPageRoute(
  builder: (_) => NextPage(),
  // or custom
  pageBuilder: (_, animation, secondaryAnimation) => ...,
  transitionsBuilder: (_, animation, __, child) =>
      SlideTransition(position: animation.drive(...), child: child),
);
```

### Performance Notes
- Use `shouldRepaint` in custom painters
- Prefer `AnimatedBuilder` over `setState` inside animation callbacks
- Avoid rebuilding large widgets on every animation tick — isolate the animated part

---

## Styling & Polish

### Elevation & Surface Colors
Use Material 3 elevation. M3 surfaces handle shadows and overlay colors automatically: `SurfaceContainer`, `SurfaceVariant`, `SurfaceTint`.

```dart
Card(
  elevation: 0,
  color: theme.colorScheme.surfaceContainerLow,
  child: ...,
);
```

### Shapes
Define `ShapeBorder` at the theme level (rounded corners):

```dart
CardTheme(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
  ),
);
```

Use asymmetric or clipped shapes sparingly for hero elements.

### Shadows and Depth
M3 surfaces handle this well. When custom needed, use `BoxDecoration` + `BoxShadow` with consistent blur and spread.

### Glassmorphism / Frosted Glass
```dart
ClipRRect(
  borderRadius: BorderRadius.circular(16),
  child: BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
    child: Container(
      color: Colors.white.withOpacity(0.2),
    ),
  ),
);
```

### Loading & Shimmer
Use `shimmer` package or custom `AnimatedContainer` for skeleton patterns:

```dart
AnimatedContainer(
  duration: Duration(milliseconds: 1500),
  color: isLight ? Colors.grey[300] : Colors.grey[700],
);
```

---

## Input & Forms

### Form Validation
Use `Form` + `GlobalKey<FormState>` + `TextFormField` with validators. Provide inline error messages.

### Material 3 Text Fields
```dart
TextField(
  decoration: InputDecoration(
    filled: true,
    fillColor: theme.colorScheme.surfaceContainerHighest,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  ),
);
```

### Input UX
- Show clear button: `suffixIcon: IconButton(icon: Icon(Icons.clear))`
- Debounce search input: use `debounce` from `dart:async` or a package
- Show character count: `buildCounter`

---

## Performance

### Rebuild Minimization
- Use `const` constructors for widgets that don't change
- Split large build methods into separate widgets
- Use `RepaintBoundary` around complex painted areas
- Use `ValueListenableBuilder` / `Consumer` / `Selector` to scope rebuilds

### Lists & Grids
Always use `ListView.builder`, `GridView.builder`, or `SliverList/SliverGrid` for dynamic/large data. Avoid `ListView(children: [...])` for lists > 50 items.

### Image Optimization
- Use `Image.network` with `cacheWidth`/`cacheHeight` for display size
- Prefer `cached_network_image` package
- Use `webp` or `avif` formats where supported
- Use `FadeInImage` with a placeholder for network images

### Avoiding Jank
- Offload heavy work to isolates (`Isolate.run` / `compute`)
- Use `addPostFrameCallback` for after-build work
- Profile with Flutter DevTools

---

## Common UI Recipes

### Gradient Background
```dart
Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Colors.blue.shade400, Colors.purple.shade500],
    ),
  ),
);
```

### Hero Animation
```dart
Hero(
  tag: 'avatar-${user.id}',
  child: CircleAvatar(backgroundImage: NetworkImage(user.avatarUrl)),
);
```

### Pull-to-Refresh
```dart
RefreshIndicator(
  onRefresh: () => viewModel.refresh(),
  child: ListView.builder(...),
);
```

### Snackbar / Toast
```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ),
);
```

### Bottom Sheet
```dart
showModalBottomSheet(
  useSafeArea: true,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  ),
  builder: (_) => DraggableScrollableSheet(...),
);
```

---

## Code Organization

```
lib/
├── app.dart                  # MaterialApp, theming, routing
├── main.dart
├── core/
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   └── app_typography.dart
│   ├── widgets/              # Reusable generic widgets
│   └── utils/
├── features/
│   └── <feature>/
│       ├── presentation/
│       │   ├── pages/
│       │   ├── widgets/
│       │   └── controllers/
│       ├── domain/
│       └── data/
└── shared/
    ├── widgets/              # Shared app-specific widgets
    └── extensions/
```

Keep widgets focused. A widget file should rarely exceed 200 lines.

---

## When to apply this skill

Activate this skill whenever the user asks to:
- Build or improve a Flutter UI
- Style or polish a Flutter screen
- Add animations or transitions
- Refactor build methods
- Implement responsive or adaptive layouts
- Fix UI performance issues in Flutter
