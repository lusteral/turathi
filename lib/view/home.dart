import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'data.dart';
import 'widgets.dart';

class GlobeHome extends StatefulWidget {
  const GlobeHome({
    super.key,
    this.onCategories,
    this.state,
    this.onProfile,
  });
  final VoidCallback? onCategories;
  final AppState? state;
  final VoidCallback? onProfile;
  @override
  State<GlobeHome> createState() => _GlobeHomeState();
}

class _GlobeHomeState extends State<GlobeHome>
    with SingleTickerProviderStateMixin {
  late final AnimationController expansion;
  late final Future<List<TourismPlace>> places;
  double angle = 0;

  @override
  void initState() {
    super.initState();
    expansion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    places = LocalTourismRepository().places();
  }

  @override
  void dispose() {
    expansion.dispose();
    super.dispose();
  }

  List<TourismPlace> _ordered(List<TourismPlace> all, List<String> images) =>
      images
          .map((image) => all.firstWhere((place) => place.image == image))
          .toList();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => AnimatedBuilder(
      animation: expansion,
      builder: (context, _) {
        final h = box.maxHeight, w = box.maxWidth, t = expansion.value;
        final maxPanel = h * .70;
        final panelHeight = 52 + (maxPanel - 52) * t;
        final globeSize = math.min(w * (.72 - .36 * t), h * (.47 - .23 * t));
        final globeCenterY = h * (.49 - .27 * t);
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fill(
              child: Image.asset('image/4.jpg', fit: BoxFit.cover),
            ),
            Positioned(
              top: globeCenterY - globeSize / 2,
              left: (w - globeSize) / 2,
              width: globeSize,
              height: globeSize,
              child: GestureDetector(
                key: const Key('globe'),
                onHorizontalDragUpdate: (d) =>
                    setState(() => angle += d.delta.dx / 200),
                child: Transform.rotate(
                  angle: angle,
                  child: Image.asset('image/2.png', fit: BoxFit.contain),
                ),
              ),
            ),
            if (t > .01)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: t,
                  child: widget.state == null
                      ? UserBannerHeader(
                          username: 'اسم المستخدم',
                          onAvatarTap: widget.onProfile,
                        )
                      : ListenableBuilder(
                          listenable: widget.state!,
                          builder: (_, _) => UserBannerHeader(
                            username: widget.state!.username,
                            profileImage: widget.state!.profileImage,
                            onAvatarTap: widget.onProfile,
                          ),
                        ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: panelHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    top: 26,
                    child: ClipRect(
                      child: FutureBuilder<List<TourismPlace>>(
                        future: places,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return const Center(
                              child: Text(
                                'تعذر تحميل المواقع',
                                style: TextStyle(color: Colors.white),
                              ),
                            );
                          }
                          if (!snapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          final all = snapshot.data!;
                          return ListView(
                            padding: EdgeInsets.zero,
                            children: [
                              ImageCarousel(
                                title: 'أهم المناطق السياحية حول العالم',
                                places: _ordered(all, [
                                  'image/7.jpg',
                                  'image/11.jpg',
                                  'image/9.jpg',
                                ]),
                              ),
                              ImageCarousel(
                                title: 'أبرز المناطق القريبة مني',
                                places: _ordered(all, [
                                  'image/10.jpg',
                                  'image/5.jpg',
                                  'image/6.jpg',
                                ]),
                                showSearch: true,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: GestureDetector(
                        key: const Key('panel_handle'),
                        behavior: HitTestBehavior.opaque,
                        onVerticalDragUpdate: (d) => expansion.value =
                            (expansion.value - d.delta.dy / (maxPanel - 52))
                                .clamp(0.0, 1.0),
                        onVerticalDragEnd: (d) {
                          if (d.primaryVelocity != null &&
                              d.primaryVelocity!.abs() > 250) {
                            if (d.primaryVelocity! < 0) {
                              expansion.forward();
                            } else {
                              expansion.reverse();
                            }
                          } else if (expansion.value >= .5) {
                            expansion.forward();
                          } else {
                            expansion.reverse();
                          }
                        },
                        onTap: () => expansion.isDismissed
                            ? expansion.forward()
                            : expansion.reverse(),
                        child: Container(
                          width: 66,
                          height: 66,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xfff3c96f), Color(0xffc68523)],
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xfff7d18a),
                              width: 3,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black38,
                                blurRadius: 10,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Icon(
                            t > .5 ? Icons.touch_app : Icons.touch_app_outlined,
                            color: Colors.black,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class ImageCarousel extends StatefulWidget {
  const ImageCarousel({
    super.key,
    required this.title,
    required this.places,
    this.showSearch = false,
  });
  final String title;
  final List<TourismPlace> places;
  final bool showSearch;
  @override
  State<ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<ImageCarousel> {
  int selected = 0;
  void move(int n) => setState(
    () =>
        selected = (selected + n + widget.places.length) % widget.places.length,
  );

  @override
  Widget build(BuildContext context) {
    final current = widget.places[selected];
    final left = widget
        .places[(selected + widget.places.length - 1) % widget.places.length];
    final right = widget.places[(selected + 1) % widget.places.length];
    final width = MediaQuery.sizeOf(context).width;
    final scaleWidth = math.min(width, 440.0);
    final cardWidth = math.min(width * .34, 150.0);
    final cardHeight = scaleWidth * .34;
    return SizedBox(
      height: widget.showSearch ? scaleWidth * .64 : scaleWidth * .59,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: Image.asset(
              current.image,
              key: ValueKey('background-${current.image}'),
              fit: BoxFit.cover,
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xc9473825), Color(0xcdebc373)],
              ),
            ),
          ),
          Column(
            children: [
              SizedBox(height: widget.showSearch ? 7 : 20),
              Text(
                widget.title,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: scaleWidth * .052,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              Expanded(
                child: GestureDetector(
                  onHorizontalDragEnd: (d) {
                    if (d.primaryVelocity != null &&
                        d.primaryVelocity!.abs() > 100) {
                      move(d.primaryVelocity! < 0 ? 1 : -1);
                    }
                  },
                  child: Row(
                    textDirection: TextDirection.ltr,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _card(
                        left,
                        cardWidth * .88,
                        cardHeight * .88,
                        active: false,
                        onTap: () => move(-1),
                        keyName: '${widget.title}_previous',
                      ),
                      _card(
                        current,
                        cardWidth,
                        cardHeight,
                        active: true,
                        onTap: () => openPlace(context, current),
                      ),
                      _card(
                        right,
                        cardWidth * .88,
                        cardHeight * .88,
                        active: false,
                        onTap: () => move(1),
                        keyName: '${widget.title}_next',
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.showSearch)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onTap: () => showInfo(
                      context,
                      'تحديد نطاق البحث',
                      'ميزة البحث الجغرافي وتحديد النطاق ستتوفر بعد ربط خدمات الموقع والخرائط.',
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xff20170d),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'تحديد رنج او منطقة محددة للبحث',
                        style: TextStyle(
                          color: const Color(0xffeac373),
                          fontSize: scaleWidth * .035,
                          decoration: TextDecoration.underline,
                          decorationColor: const Color(0xffeac373),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card(
    TourismPlace place,
    double width,
    double height, {
    required bool active,
    required VoidCallback onTap,
    String? keyName,
  }) => GestureDetector(
    key: keyName == null ? null : Key(keyName),
    onTap: onTap,
    child: SizedBox(
      width: width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: width,
            height: height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: active ? Border.all(color: Colors.black, width: 1.2) : null,
            ),
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                active ? Colors.transparent : const Color(0x660d1c1e),
                BlendMode.srcOver,
              ),
              child: Image.asset(
                place.image,
                key: active ? ValueKey(place.image) : null,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            place.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    ),
  );
}

void openPlace(BuildContext context, TourismPlace place) => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => Scaffold(
      appBar: CustomHeader(place.name, back: true),
      bottomNavigationBar: nestedNavigation(context, 0),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(place.image, height: 240, fit: BoxFit.cover),
          ),
          const SizedBox(height: 18),
          Text(place.name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          const Text('تفاصيل هذا الموقع ستتوفر بعد ربط مصدر البيانات.'),
        ],
      ),
    ),
  ),
);
