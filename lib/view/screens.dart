import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'data.dart';
import 'widgets.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({
    super.key,
    required this.state,
    this.onBack,
    this.onProfileTap,
  });
  final AppState state;
  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    final items = <(String, String, Widget Function())>[
      (
        'مصورين التراث',
        'image/photographer.jpg',
        () => HeritagePhotographersScreen(state: state),
      ),
      (
        'طلب سياحة لمنطقة تراثية',
        'image/8.jpg',
        () => TourismRequestScreen(state: state),
      ),
      ('خدمات الزوار', 'image/visitors.jpg', () => const VisitorServicesScreen()),
      ('بودكاست تاريخي', 'image/podcast.jpg', () => const PodcastScreen()),
    ];
    return Scaffold(
      body: Column(
        children: [
          ListenableBuilder(
            listenable: state,
            builder: (_, _) => UserBannerHeader(
              username: state.username,
              profileImage: state.profileImage,
              showBack: true,
              onBack: onBack,
              onAvatarTap: onProfileTap,
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, i) {
                final item = items[i];
                return Material(
                  color: cream,
                  borderRadius: BorderRadius.circular(18),
                  elevation: 2,
                  shadowColor: Colors.black26,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => item.$3()),
                    ),
                    child: SizedBox(
                      height: 98,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(item.$2, fit: BoxFit.cover),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                item.$1,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: dark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class HeritagePhotographersScreen extends StatefulWidget {
  const HeritagePhotographersScreen({super.key, required this.state});
  final AppState state;
  @override
  State<HeritagePhotographersScreen> createState() =>
      _HeritagePhotographersScreenState();
}

class _HeritagePhotographersScreenState
    extends State<HeritagePhotographersScreen> {
  final form = GlobalKey<FormState>();

  Future<void> pick() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => widget.state.selectedImage = bytes);
    } catch (_) {
      if (mounted) {
        showInfo(
          context,
          'اختيار الصورة',
          'تعذر فتح معرض الصور على هذا الجهاز.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const CustomHeader('مصورين التراث', back: true),
    bottomNavigationBar: nestedNavigation(context, 1),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: pick,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                height: 155,
                decoration: BoxDecoration(
                  color: cream,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: widget.state.selectedImage == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 44,
                            color: dark,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'اضافة صورة بانوراما',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: dark,
                            ),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.memory(
                          widget.state.selectedImage!,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            CustomDropdown(
              label: 'المنطقة التراثية',
              items: const [
                'معالم أثرية',
                'مدن تاريخية',
                'قلاع وحصون',
                'متاحف',
                'مواقع طبيعية',
              ],
              value: widget.state.category,
              borderRadius: 18,
              onChanged: (v) => setState(() => widget.state.category = v),
            ),
            const SizedBox(height: 10),
            CustomDropdown(
              label: 'الدولة',
              items: const [
                'اليمن',
                'السعودية',
                'مصر',
                'الأردن',
                'عُمان',
                'المغرب',
                'أخرى',
              ],
              value: widget.state.country,
              borderRadius: 18,
              onChanged: (v) => setState(() => widget.state.country = v),
            ),
            const SizedBox(height: 10),
            CustomDropdown(
              label: 'المحافظة',
              items: const [
                'صنعاء',
                'عدن',
                'تعز',
                'مأرب',
                'حضرموت',
                'إب',
                'أخرى',
              ],
              value: widget.state.governorate,
              borderRadius: 18,
              onChanged: (v) => setState(() => widget.state.governorate = v),
            ),
            const SizedBox(height: 10),
            CustomTextField(
              label: 'اسم المنطقة',
              initialValue: widget.state.locationName,
              fillColor: cream,
              borderRadius: 18,
              onChanged: (v) => widget.state.locationName = v,
              validator: requiredValue,
            ),
            const SizedBox(height: 10),
            CustomTextField(
              label: 'اضافة وصف',
              initialValue: widget.state.locationDescription,
              fillColor: cream,
              borderRadius: 18,
              onChanged: (v) => widget.state.locationDescription = v,
              validator: requiredValue,
            ),
            const SizedBox(height: 20),
            CustomButton(
              'التالي',
              width: 170,
              borderRadius: 16,
              onPressed: () {
                if (form.currentState!.validate()) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PhotographerDetailsScreen(state: widget.state),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class PhotographerDetailsScreen extends StatefulWidget {
  const PhotographerDetailsScreen({super.key, required this.state});
  final AppState state;
  @override
  State<PhotographerDetailsScreen> createState() =>
      _PhotographerDetailsScreenState();
}

class _PhotographerDetailsScreenState extends State<PhotographerDetailsScreen> {
  final form = GlobalKey<FormState>();

  Future<void> pickPhotoDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: widget.state.photoDate ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (d != null && mounted) setState(() => widget.state.photoDate = d);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.state.photoDate;
    return Scaffold(
      appBar: const CustomHeader('البيانات الشخصية', back: true),
      bottomNavigationBar: nestedNavigation(context, 1),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  color: cream,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CustomTextField(
                      label: 'أسم المصور',
                      initialValue: widget.state.personName,
                      borderRadius: 24,
                      onChanged: (v) => widget.state.personName = v,
                      validator: requiredValue,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'رقم التواصل',
                      initialValue: widget.state.phone,
                      borderRadius: 24,
                      onChanged: (v) => widget.state.phone = v,
                      keyboardType: TextInputType.phone,
                      validator: (v) =>
                          v == null ||
                              !RegExp(r'^[+0-9٠-٩\s-]{7,20}$').hasMatch(v)
                          ? 'أدخل رقم تواصل صالحاً'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      key: ValueKey(d),
                      label: 'تاريخ التقاط الصورة',
                      initialValue: d == null
                          ? ''
                          : '${d.year}/${d.month}/${d.day}',
                      borderRadius: 24,
                      readOnly: true,
                      onTap: pickPhotoDate,
                      validator: requiredValue,
                      suffixIcon: const Icon(
                        Icons.calendar_month,
                        color: brown,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              CustomButton(
                'رفع',
                width: 170,
                borderRadius: 16,
                onPressed: () {
                  if (form.currentState!.validate()) {
                    showInfo(
                      context,
                      'تم الرفع بنجاح',
                      'تم حفظ بيانات الموقع والمصور مؤقتاً أثناء تشغيل التطبيق.',
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.state, this.onBack});
  final AppState state;
  final VoidCallback? onBack;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _pickProfileImage() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => widget.state.profileImage = bytes);
      widget.state.refresh();
    } catch (_) {
      if (mounted) {
        showInfo(
          context,
          'صورة الحساب',
          'تعذر فتح معرض الصور على هذا الجهاز.',
        );
      }
    }
  }

  void _onAvatarTap() {
    if (widget.state.profileImage == null) {
      _pickProfileImage();
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('تغيير صورة الحساب'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickProfileImage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('إزالة الصورة', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(sheetContext);
                setState(() => widget.state.profileImage = null);
                widget.state.refresh();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SingleChildScrollView(
      child: Column(
        children: [
          Container(
            height: 205,
            width: double.infinity,
            decoration: const BoxDecoration(gradient: headerGradient),
            child: SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  Positioned(
                    top: 6,
                    left: 8,
                    child: IconButton(
                      onPressed:
                          widget.onBack ?? () => Navigator.maybePop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: dark,
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                  ),
                  Center(
                    child: GestureDetector(
                      key: const Key('profile_avatar'),
                      onTap: _onAvatarTap,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 90,
                            height: 90,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: const Color(0xffe0b25c),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: dark.withValues(alpha: .25),
                                width: 1.5,
                              ),
                            ),
                            child: widget.state.profileImage != null
                                ? Image.memory(
                                    widget.state.profileImage!,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(
                                    Icons.person_outline,
                                    size: 46,
                                    color: dark,
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: cream,
                                shape: BoxShape.circle,
                                border: Border.all(color: dark, width: 1),
                              ),
                              child: const Icon(
                                Icons.camera_alt_outlined,
                                size: 15,
                                color: dark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -28),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
              decoration: BoxDecoration(
                color: const Color(0xffe5b85c),
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  CustomTextField(
                    label: 'اسم المستخدم',
                    borderRadius: 22,
                    initialValue: widget.state.username,
                    onChanged: (v) {
                      widget.state.username = v;
                      widget.state.refresh();
                    },
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'الايميل',
                    borderRadius: 22,
                    initialValue: widget.state.email,
                    onChanged: (v) {
                      widget.state.email = v;
                      widget.state.refresh();
                    },
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  CustomDropdown(
                    label: 'اللغة',
                    fillColor: Colors.white,
                    borderRadius: 22,
                    items: const ['العربية', 'English'],
                    value: widget.state.language,
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => widget.state.language = v);
                      appLocale.value = v == 'English'
                          ? const Locale('en')
                          : const Locale('ar');
                      widget.state.refresh();
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: CustomButton(
              'حفظ التعديلات',
              width: 170,
              borderRadius: 16,
              onPressed: () {
                widget.state.refresh();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم حفظ بيانات الحساب مؤقتاً على هذه الجلسة'),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}

class VisitorServicesScreen extends StatelessWidget {
  const VisitorServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = <(String, IconData)>[
      ('حجز وسيلة نقل', Icons.directions_car),
      ('حجز إقامة', Icons.home),
      ('المرافق العامة', Icons.family_restroom),
      ('مطاعم شعبية', Icons.restaurant),
    ];
    return Scaffold(
      appBar: const CustomHeader('', back: true),
      bottomNavigationBar: nestedNavigation(context, 1),
      body: LayoutBuilder(
        builder: (context, box) => ListView(
          padding: const EdgeInsets.all(18),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 175,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset('image/visitors.jpg', fit: BoxFit.cover),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.center,
                          colors: [Colors.black54, Colors.transparent],
                        ),
                      ),
                    ),
                    const Positioned(
                      top: 14,
                      left: 16,
                      right: 16,
                      child: Text(
                        'خدمات الزوار',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: box.maxWidth > 500 ? 1.5 : 1.05,
              ),
              itemCount: services.length,
              itemBuilder: (context, i) {
                final s = services[i];
                return ServiceCard(
                  title: s.$1,
                  icon: s.$2,
                  onTap: () => servicePage(context, s.$1),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

void servicePage(BuildContext context, String title) => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => Scaffold(
      appBar: CustomHeader(title, back: true),
      bottomNavigationBar: nestedNavigation(context, 1),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'خدمة $title ستتوفر بعد ربطها بمزود الخدمة.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    ),
  ),
);

class TourismRequestScreen extends StatefulWidget {
  const TourismRequestScreen({super.key, required this.state});
  final AppState state;
  @override
  State<TourismRequestScreen> createState() => _TourismRequestScreenState();
}

class _TourismRequestScreenState extends State<TourismRequestScreen> {
  final form = GlobalKey<FormState>();
  final regions = const [
    'مدينة صنعاء القديمة',
    'معبد أوام - مأرب',
    'شبام حضرموت',
    'جزيرة سقطرى',
    'قلعة القاهرة - تعز',
    'البتراء',
    'الأهرامات',
  ];

  Future<void> pickTripDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: widget.state.tripDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (d != null && mounted) setState(() => widget.state.tripDate = d);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.state.tripDate;
    final selectedType = widget.state.tourismType;
    return Scaffold(
      appBar: const CustomHeader('', back: true),
      bottomNavigationBar: nestedNavigation(context, 1),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: 165,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset('image/8.jpg', fit: BoxFit.cover),
                      const Positioned(
                        top: 12,
                        left: 16,
                        right: 16,
                        child: Text(
                          'طلب سياحة لمنطقة تراثية',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: dark,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              CustomDropdown(
                label: 'اختيار المنطقة التراثية',
                items: regions,
                value: widget.state.heritageRegion,
                fillColor: cream,
                borderRadius: 22,
                onChanged: (v) =>
                    setState(() => widget.state.heritageRegion = v),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                key: ValueKey(d),
                label: 'تاريخ الرحلة',
                initialValue: d == null ? '' : '${d.year}/${d.month}/${d.day}',
                fillColor: cream,
                borderRadius: 22,
                readOnly: true,
                onTap: pickTripDate,
                validator: requiredValue,
                suffixIcon: const Icon(
                  Icons.calendar_month_outlined,
                  color: dark,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'نوع السياحة',
                style: TextStyle(fontWeight: FontWeight.bold, color: dark),
              ),
              const SizedBox(height: 8),
              Row(
                children: ['عائلية', 'جماعية', 'فردية']
                    .map(
                      (v) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Center(
                              child: Text(
                                v,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: dark,
                                ),
                              ),
                            ),
                            selected: selectedType == v,
                            selectedColor: const Color(0xffe5b450),
                            backgroundColor: cream,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            onSelected: (_) =>
                                setState(() => widget.state.tourismType = v),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 24),
              CustomButton(
                'تأكيد الطلب',
                width: 220,
                borderRadius: 22,
                backgroundColor: cream,
                foregroundColor: dark,
                onPressed: () {
                  if (!form.currentState!.validate()) return;
                  if (widget.state.tourismType == null) {
                    showInfo(
                      context,
                      'نوع السياحة',
                      'يرجى اختيار نوع السياحة (عائلية، جماعية، أو فردية).',
                    );
                    return;
                  }
                  final tripDate = widget.state.tripDate!;
                  final dateText =
                      '${tripDate.year}/${tripDate.month}/${tripDate.day}';
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: const CustomHeader('ملخص الطلب', back: true),
                        bottomNavigationBar: nestedNavigation(context, 1),
                        body: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'المنطقة: ${widget.state.heritageRegion}\n'
                              'تاريخ الرحلة: $dateText\n'
                              'نوع السياحة: ${widget.state.tourismType}\n\n'
                              'تم تسجيل الطلب مؤقتاً، وسيتم تأكيده بعد ربط خدمة الحجوزات.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PodcastScreen extends StatelessWidget {
  const PodcastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const episodes = [
      (
        'الحضارة الإغريقية',
        'رحلة صوتية تستعرض إرث الفلسفة والعمارة الإغريقية وأشهر معالمها التاريخية.',
      ),
      (
        'قصة تمثال الحرية',
        'كيف أُهدي تمثال الحرية وما الدلالات التاريخية والهندسية وراء تصميمه.',
      ),
      (
        'ملكة سبأ',
        'قصة مملكة سبأ وحكمتها وتأثيرها في طرق التجارة والحضارة اليمنية القديمة.',
      ),
      (
        'حضارة مأرب',
        'تاريخ سد مأرب العظيم ومعبد أوام وعبقرية الهندسة المائية القديمة.',
      ),
    ];
    return Scaffold(
      appBar: const CustomHeader('', back: true),
      bottomNavigationBar: nestedNavigation(context, 1),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 165,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('image/podcast.jpg', fit: BoxFit.cover),
                  const Positioned(
                    top: 14,
                    left: 16,
                    right: 16,
                    child: Text(
                      'بودكاست تاريخي',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          ...episodes.map(
            (ep) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: cream,
                borderRadius: BorderRadius.circular(16),
                elevation: 2,
                shadowColor: Colors.black26,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  leading: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xffecc56d),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.play_circle_outline,
                      color: dark,
                      size: 28,
                    ),
                  ),
                  title: Text(
                    ep.$1,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PodcastEpisodeScreen(title: ep.$1, summary: ep.$2),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PodcastEpisodeScreen extends StatefulWidget {
  const PodcastEpisodeScreen({
    super.key,
    required this.title,
    required this.summary,
  });
  final String title;
  final String summary;

  @override
  State<PodcastEpisodeScreen> createState() => _PodcastEpisodeScreenState();
}

class _PodcastEpisodeScreenState extends State<PodcastEpisodeScreen> {
  bool playing = false;
  double progress = 0.25;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CustomHeader(widget.title, back: true),
    bottomNavigationBar: nestedNavigation(context, 1),
    body: LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (box.maxHeight - 40).clamp(0.0, double.infinity),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'image/podcast.jpg',
                  height: 165,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.summary,
                textAlign: TextAlign.center,
                style: const TextStyle(color: brown, height: 1.5),
              ),
              const SizedBox(height: 18),
              Slider(
                value: progress,
                activeColor: gold,
                inactiveColor: cream,
                onChanged: (v) => setState(() => progress = v),
              ),
              IconButton(
                iconSize: 60,
                color: brown,
                onPressed: () => setState(() => playing = !playing),
                icon: Icon(
                  playing
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_filled,
                ),
              ),
              Text(
                playing ? 'جاري التشغيل (معاينة واجهة)...' : 'اضغط للتشغيل',
                style: const TextStyle(color: brown, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
