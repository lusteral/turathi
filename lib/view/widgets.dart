import 'dart:typed_data';
import 'package:flutter/material.dart';

const gold = Color(0xffedbf63);
const cream = Color(0xfff5dfb1);
const brown = Color(0xff886f4d);
const dark = Color(0xff251e18);

final ValueNotifier<int> appTab = ValueNotifier<int>(0);
final ValueNotifier<Locale> appLocale = ValueNotifier<Locale>(const Locale('ar'));

Widget nestedNavigation(BuildContext context, int index) =>
    CustomBottomNavigation(
      index: index,
      onSelect: (i) {
        appTab.value = i;
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
    );
const headerGradient = LinearGradient(
  colors: [Color(0xff533015), Color(0xffeabd68)],
);

class UserBannerHeader extends StatelessWidget {
  const UserBannerHeader({
    super.key,
    required this.username,
    this.profileImage,
    this.showBack = false,
    this.onBack,
    this.onAvatarTap,
  });
  final String username;
  final Uint8List? profileImage;
  final bool showBack;
  final VoidCallback? onBack;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final displayName = username.trim().isEmpty ? 'اسم المستخدم' : username;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: const BoxDecoration(gradient: headerGradient),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 60,
          child: Row(
            textDirection: TextDirection.ltr,
            children: [
              if (showBack)
                IconButton(
                  onPressed: onBack ?? () => Navigator.maybePop(context),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: dark,
                    textDirection: TextDirection.ltr,
                  ),
                ),
              Image.asset('image/3.png', width: 36, height: 54),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: dark,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: onAvatarTap,
                child: Container(
                  width: 48,
                  height: 48,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: const Color(0xffe0b25c),
                    shape: BoxShape.circle,
                    border: Border.all(color: dark.withValues(alpha: .35), width: 1.2),
                  ),
                  child: profileImage != null
                      ? Image.memory(profileImage!, fit: BoxFit.cover)
                      : const Icon(Icons.person_outline, size: 28, color: dark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomHeader extends StatelessWidget implements PreferredSizeWidget {
  const CustomHeader(
    this.title, {
    super.key,
    this.back = false,
    this.onBack,
  });
  final String title;
  final bool back;
  final VoidCallback? onBack;
  @override
  Size get preferredSize => const Size.fromHeight(64);
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(gradient: headerGradient),
    child: SafeArea(
      bottom: false,
      child: SizedBox(
        height: 64,
        child: Row(
          textDirection: TextDirection.ltr,
          children: [
            const SizedBox(width: 8),
            if (back)
              IconButton(
                onPressed: onBack ?? () => Navigator.maybePop(context),
                icon: const Icon(
                  Icons.arrow_back,
                  color: dark,
                  textDirection: TextDirection.ltr,
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Image.asset('image/3.png', width: 32, height: 45),
              ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: dark,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
            const SizedBox(width: 56),
          ],
        ),
      ),
    ),
  );
}

class CustomButton extends StatelessWidget {
  const CustomButton(
    this.text, {
    super.key,
    required this.onPressed,
    this.backgroundColor = brown,
    this.foregroundColor = Colors.white,
    this.borderRadius = 15,
    this.width,
  });
  final String text;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final double borderRadius;
  final double? width;
  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      height: 44,
      width: width,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
    return width == null ? button : Center(child: button);
  }
}

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.label,
    this.initialValue,
    this.onChanged,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
    this.readOnly = false,
    this.onTap,
    this.fillColor = Colors.white,
    this.borderRadius = 14,
  });
  final String label;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final bool obscureText, readOnly;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final VoidCallback? onTap;
  final Color fillColor;
  final double borderRadius;
  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: initialValue,
    onChanged: onChanged,
    obscureText: obscureText,
    keyboardType: keyboardType,
    validator: validator,
    readOnly: readOnly,
    onTap: onTap,
    decoration: InputDecoration(
      hintText: label,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: fillColor == Colors.white
            ? BorderSide(color: gold.withValues(alpha: .45))
            : BorderSide.none,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: const BorderSide(color: Colors.red),
      ),
    ),
  );
}

class CustomDropdown extends StatelessWidget {
  const CustomDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    this.fillColor = cream,
    this.borderRadius = 14,
    this.validator,
  });
  final String label;
  final List<String> items;
  final String? value;
  final ValueChanged<String?> onChanged;
  final Color fillColor;
  final double borderRadius;
  final String? Function(String?)? validator;
  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    initialValue: value,
    isExpanded: true,
    iconEnabledColor: dark,
    decoration: InputDecoration(
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide.none,
      ),
    ),
    hint: Text(label),
    items: items
        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
        .toList(),
    onChanged: onChanged,
    validator: validator ?? (v) => v == null ? 'يرجى اختيار $label' : null,
  );
}

class CustomBottomNavigation extends StatelessWidget {
  const CustomBottomNavigation({
    super.key,
    required this.index,
    required this.onSelect,
  });
  final int index;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) => Container(
    color: dark,
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 62,
        child: Row(
          textDirection: TextDirection.rtl,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _item(Icons.person_outline, 'الحساب', 2),
            _item(Icons.list_alt_rounded, 'الخدمات', 1),
          ],
        ),
      ),
    ),
  );
  Widget _item(IconData icon, String text, int i) {
    final active = index == i;
    final color = active ? gold : const Color(0xffb8a78c);
    return Expanded(
      child: InkWell(
        onTap: () => onSelect(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: cream,
    borderRadius: BorderRadius.circular(22),
    elevation: 2,
    shadowColor: Colors.black26,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 44, color: dark),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: dark,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void showInfo(BuildContext context, String title, String message) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
String? requiredValue(String? value) =>
    value == null || value.trim().isEmpty ? 'هذا الحقل مطلوب' : null;
