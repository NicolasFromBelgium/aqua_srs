import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:aqua_srs/brand.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final brand = await Brand.load();
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: brand.ink,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(BrandApp(brand: brand));
}

class BrandApp extends StatelessWidget {
  const BrandApp({super.key, required this.brand});

  final Brand brand;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: brand.name,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Barlow',
        scaffoldBackgroundColor: brand.paper,
      ),
      home: LaunchPage(brand: brand),
    );
  }
}

class LaunchPage extends StatefulWidget {
  const LaunchPage({super.key, required this.brand});

  final Brand brand;

  @override
  State<LaunchPage> createState() => _LaunchPageState();
}

class _LaunchPageState extends State<LaunchPage> with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 3400);

  late final AnimationController _controller;
  var _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brand = widget.brand;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final light = Curves.easeInOut.transform(_interval(t, 0.58, 0.80));
        final background = Color.lerp(brand.ink, brand.paper, light)!;
        final overlay = light > 0.55
            ? SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: background,
                systemNavigationBarIconBrightness: Brightness.dark,
              )
            : SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: background,
                systemNavigationBarIconBrightness: Brightness.light,
              );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlay,
          child: Scaffold(
            backgroundColor: background,
            body: LayoutBuilder(
              builder: (context, constraints) {
                return _LaunchScene(
                  brand: brand,
                  t: t,
                  light: light,
                  size: constraints.biggest,
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _LaunchScene extends StatelessWidget {
  const _LaunchScene({
    required this.brand,
    required this.t,
    required this.light,
    required this.size,
  });

  final Brand brand;
  final double t;
  final double light;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final square = (size.shortestSide * 0.145).clamp(44.0, 62.0);
    final gap = square * 4 / 21;
    final mark = square * 2 + gap;
    final markLeft = (size.width - mark) / 2;
    final markTop = size.height * 0.36 - mark / 2;

    final homes = <Offset>[
      Offset(markLeft, markTop),
      Offset(markLeft + square + gap, markTop),
      Offset(markLeft + square + gap, markTop + square + gap),
      Offset(markLeft, markTop + square + gap),
    ];
    final inset = 22.0;
    final starts = <Offset>[
      Offset(inset, pad.top + inset),
      Offset(size.width - square - inset, pad.top + inset),
      Offset(size.width - square - inset, size.height - square - pad.bottom - inset),
      Offset(inset, size.height - square - pad.bottom - inset),
    ];

    final word = Curves.easeOut.transform(_interval(t, 0.38, 0.56));
    final hello = Curves.easeOut.transform(_interval(t, 0.78, 0.94));
    final wordTop = markTop + mark + 26;

    return Stack(
      children: [
        for (var i = 0; i < 4; i++)
          _Square(
            index: i,
            color: brand.mark,
            from: starts[i],
            to: homes[i],
            size: square,
            progress: Curves.easeOutCubic.transform(_interval(t, 0.04 + i * 0.045, 0.34 + i * 0.045)),
          ),
        Positioned(
          left: 28,
          right: 28,
          top: wordTop,
          child: Column(
            children: [
              Opacity(
                key: const Key('wordmark'),
                opacity: word,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: brand.wordmarkLead,
                        style: TextStyle(color: Color.lerp(Colors.white, brand.ink, light)),
                      ),
                      TextSpan(
                        text: brand.wordmarkAccent,
                        style: TextStyle(color: Color.lerp(brand.accentBright, brand.accent, light)),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 34,
                    letterSpacing: -1.3,
                    height: 0.9,
                  ),
                ),
              ),
              const SizedBox(height: 36),
              Opacity(
                key: const Key('welcome'),
                opacity: hello,
                child: _WelcomeCopy(brand: brand),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Square extends StatelessWidget {
  const _Square({
    required this.index,
    required this.color,
    required this.from,
    required this.to,
    required this.size,
    required this.progress,
  });

  final int index;
  final Color color;
  final Offset from;
  final Offset to;
  final double size;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final pos = Offset.lerp(from, to, progress)!;
    return Positioned(
      left: pos.dx,
      top: pos.dy,
      child: Transform.scale(
        scale: 0.78 + 0.22 * progress,
        child: Semantics(
          excludeSemantics: true,
          child: Container(
            key: Key('mark-square-$index'),
            width: size,
            height: size,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _WelcomeCopy extends StatelessWidget {
  const _WelcomeCopy({required this.brand});

  final Brand brand;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          brand.welcome,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: brand.ink,
            fontSize: 40,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.8,
            height: 1.05,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          brand.tagline,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: brand.muted,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

double _interval(double t, double start, double end) {
  if (t <= start) return 0;
  if (t >= end) return 1;
  return (t - start) / (end - start);
}
