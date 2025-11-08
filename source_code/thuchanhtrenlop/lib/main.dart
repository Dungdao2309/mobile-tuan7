import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

const String kBgColorKey = 'bg_color_key';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Color _backgroundColor = Colors.white;
  String _selectedKey = 'none';

  final Map<String, Color> _colorMap = {
    'blue': const Color(0xFFBBDEFB), // xanh nhạt
    'pink': const Color(0xFFF8BBD0), // hồng nhạt
    'black': const Color(0xFF000000), // đen
  };

  @override
  void initState() {
    super.initState();
    _loadSavedColor();
  }

  Future<void> _loadSavedColor() async {
    final prefs = await SharedPreferences.getInstance();
    final savedKey = prefs.getString(kBgColorKey) ?? 'none';
    setState(() {
      _selectedKey = savedKey;
      _backgroundColor = _colorMap[savedKey] ?? Colors.white;
    });
  }

  Future<void> _saveColor() async {
    if (_selectedKey == 'none') {
      _showSnack('Vui lòng chọn một màu trước khi lưu.');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kBgColorKey, _selectedKey);
    _showSnack('✅ Đã lưu màu nền.');
  }

  Future<void> _resetColor() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(kBgColorKey);
    setState(() {
      _selectedKey = 'none';
      _backgroundColor = Colors.white;
    });
    _showSnack('Đã đặt lại màu mặc định.');
  }

  void _selectColor(String key) {
    setState(() {
      _selectedKey = key;
      _backgroundColor = _colorMap[key] ?? Colors.white;
    });
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Color _contentColorFor(Color bg) {
    return bg.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }

  Widget _buildColorButton(String key) {
    final color = _colorMap[key] ?? Colors.grey;
    final isSelected = key == _selectedKey;
    final contentColor = _contentColorFor(color);

    return GestureDetector(
      onTap: () => _selectColor(key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: isSelected ? 100 : 80,
        height: isSelected ? 100 : 80,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? contentColor : Colors.grey.shade400,
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ]
              : [],
        ),
        child: isSelected
            ? Icon(Icons.check, size: 36, color: contentColor)
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chọn giao diện',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: _backgroundColor,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Chọn màu nền:',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildColorButton('blue'),
                      const SizedBox(width: 16),
                      _buildColorButton('pink'),
                      const SizedBox(width: 16),
                      _buildColorButton('black'),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _saveColor,
                        icon: const Icon(Icons.save),
                        label: const Text(
                          'Lưu màu',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      OutlinedButton.icon(
                        onPressed: _resetColor,
                        icon: const Icon(Icons.restore, color: Colors.white),
                        label: const Text(
                          'Đặt lại',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.lightBlue,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          side: const BorderSide(color: Colors.white30),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
