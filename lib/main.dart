import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LuxuryGiftsApp());
}

class GiftItem {
  final String id;
  final String title;
  final String category;
  final String imagePath;
  final bool isAsset;

  GiftItem({
    required this.id,
    required this.title,
    required this.category,
    required this.imagePath,
    required this.isAsset,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'imagePath': imagePath,
        'isAsset': isAsset,
      };

  factory GiftItem.fromJson(Map<String, dynamic> json) => GiftItem(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        category: json['category'] ?? 'هدايا',
        imagePath: json['imagePath'] ?? '',
        isAsset: json['isAsset'] ?? false,
      );
}

class GiftOrder {
  final String orderId;
  final String customerName;
  final String customerPhone;
  final String recipientName;
  final String address;
  final String notes;
  final String giftTitle;
  final String? giftImagePath;
  final bool giftIsAsset;
  final String? customerPhotoPath;
  String status;

  GiftOrder({
    required this.orderId,
    required this.customerName,
    required this.customerPhone,
    required this.recipientName,
    required this.address,
    required this.notes,
    required this.giftTitle,
    this.giftImagePath,
    this.giftIsAsset = false,
    this.customerPhotoPath,
    this.status = 'جديد',
  });

  Map<String, dynamic> toJson() => {
        'orderId': orderId,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'recipientName': recipientName,
        'address': address,
        'notes': notes,
        'giftTitle': giftTitle,
        'giftImagePath': giftImagePath,
        'giftIsAsset': giftIsAsset,
        'customerPhotoPath': customerPhotoPath,
        'status': status,
      };

  factory GiftOrder.fromJson(Map<String, dynamic> json) => GiftOrder(
        orderId: json['orderId'] ?? '',
        customerName: json['customerName'] ?? '',
        customerPhone: json['customerPhone'] ?? '',
        recipientName: json['recipientName'] ?? '',
        address: json['address'] ?? '',
        notes: json['notes'] ?? '',
        giftTitle: json['giftTitle'] ?? '',
        giftImagePath: json['giftImagePath'],
        giftIsAsset: json['giftIsAsset'] ?? false,
        customerPhotoPath: json['customerPhotoPath'],
        status: json['status'] ?? 'جديد',
      );
}

class LuxuryGiftsApp extends StatelessWidget {
  const LuxuryGiftsApp({super.key});

  @override
  Widget build(BuildContext context) {
    const creamBg = Color(0xFFFAF6F0);
    const gold = Color(0xFFB08952);
    const darkText = Color(0xFF2A241F);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'دار الهدايا الفاخرة',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: creamBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          primary: gold,
          surface: Colors.white,
          onSurface: darkText,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: darkText,
          elevation: 0.5,
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _adminCode = '773331';
  static const String _defaultWhatsapp = '967773542908';

  final List<String> _bundledAssets = const [
    'assets/gifts/gift_01.jpg',
  'assets/gifts/gift_02.jpg',
  'assets/gifts/gift_03.jpg',
  'assets/gifts/gift_04.jpg',
  'assets/gifts/gift_05.jpg',
  'assets/gifts/gift_06.jpg',
  'assets/gifts/gift_07.jpg',
  'assets/gifts/gift_08.jpg',
  'assets/gifts/gift_09.jpg',
  'assets/gifts/gift_10.jpg',
  'assets/gifts/gift_11.jpg',
  'assets/gifts/gift_12.jpg',
  'assets/gifts/gift_13.jpg',
  'assets/gifts/gift_14.jpg',
  'assets/gifts/gift_15.jpg',
  'assets/gifts/gift_16.jpg',
  'assets/gifts/gift_17.jpg',
  'assets/gifts/gift_18.jpg',
  'assets/gifts/gift_19.jpg',
  'assets/gifts/gift_20.jpg',
  'assets/gifts/gift_21.jpg'
  ];

  final ImagePicker _picker = ImagePicker();
  String _whatsapp = _defaultWhatsapp;
  List<GiftItem> _gifts = [];
  List<GiftOrder> _orders = [];
  String _selectedCategory = 'الكل';
  GiftItem? _selectedGift;
  String? _customerPhotoPath;
  bool _isAdminUnlocked = false;
  int _tabIndex = 0;

  final _customerNameCtrl = TextEditingController();
  final _customerPhoneCtrl = TextEditingController();
  final _recipientNameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _newGiftTitleCtrl = TextEditingController();
  final _newGiftCatCtrl = TextEditingController(text: 'هدايا فاخرة');
  String? _newGiftPhotoPath;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _whatsapp = prefs.getString('store_whatsapp') ?? _defaultWhatsapp;
    _whatsappCtrl.text = _whatsapp;

    final rawGifts = prefs.getString('gifts_list');
    if (rawGifts != null) {
      final decoded = jsonDecode(rawGifts) as List<dynamic>;
      _gifts = decoded.map((e) => GiftItem.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      _gifts = List.generate(_bundledAssets.length, (i) {
        final idx = i + 1;
        String cat = 'هدايا فاخرة';
        if (idx == 8 || idx == 13) cat = 'ورد وشوكولاتة';
        if (idx == 19 || idx == 20 || idx == 21) cat = 'عطور وتنسيقات';
        return GiftItem(
          id: 'asset_$idx',
          title: 'هدية مميزة #$idx',
          category: cat,
          imagePath: _bundledAssets[i],
          isAsset: true,
        );
      });
    }

    final rawOrders = prefs.getString('orders_list');
    if (rawOrders != null) {
      final decoded = jsonDecode(rawOrders) as List<dynamic>;
      _orders = decoded.map((e) => GiftOrder.fromJson(e as Map<String, dynamic>)).toList();
    }

    if (mounted) setState(() {});
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('store_whatsapp', _whatsapp);
    await prefs.setString('gifts_list', jsonEncode(_gifts.map((e) => e.toJson()).toList()));
    await prefs.setString('orders_list', jsonEncode(_orders.map((e) => e.toJson()).toList()));
  }

  Future<String?> _pickAndCopyImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return null;
    final dir = await getApplicationDocumentsDirectory();
    final destDir = Directory('${dir.path}/gift_images');
    if (!await destDir.exists()) await destDir.create(recursive: true);
    final destPath = '${destDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy(destPath);
    return destPath;
  }

  Future<File?> _resolveAssetToTempFile(String assetPath, String name) async {
    try {
      final data = await DefaultAssetBundle.of(context).load(assetPath);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$name');
      await file.writeAsBytes(data.buffer.asUint8List());
      return file;
    } catch (_) {
      return null;
    }
  }

  Future<void> _submitOrder() async {
    if (_customerNameCtrl.text.trim().isEmpty ||
        _customerPhoneCtrl.text.trim().isEmpty ||
        _recipientNameCtrl.text.trim().isEmpty ||
        _addressCtrl.text.trim().isEmpty) {
      _showSnack('يرجى تعبئة بيانات العميل والمستلم والعنوان.');
      return;
    }

    final orderId = 'GFT-${100000 + DateTime.now().millisecondsSinceEpoch % 900000}';
    final order = GiftOrder(
      orderId: orderId,
      customerName: _customerNameCtrl.text.trim(),
      customerPhone: _customerPhoneCtrl.text.trim(),
      recipientName: _recipientNameCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      giftTitle: _selectedGift?.title ?? 'بدون اختيار من المعرض',
      giftImagePath: _selectedGift?.imagePath,
      giftIsAsset: _selectedGift?.isAsset ?? false,
      customerPhotoPath: _customerPhotoPath,
      status: 'جديد',
    );

    _orders.insert(0, order);
    await _saveData();
    setState(() {});

    final msg = [
      '*طلب هدية جديد*',
      'رقم الطلب: $orderId',
      'العميل: ${order.customerName} (${order.customerPhone})',
      'المستلم: ${order.recipientName}',
      'العنوان: ${order.address}',
      'الهدية: ${order.giftTitle}',
      if (order.notes.isNotEmpty) 'ملاحظات: ${order.notes}',
    ].join('\n');

    final phone = _whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    final waUri = Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(msg)}');

    final List<XFile> files = [];
    if (_customerPhotoPath != null && File(_customerPhotoPath!).existsSync()) {
      files.add(XFile(_customerPhotoPath!));
    }
    if (_selectedGift != null) {
      if (_selectedGift!.isAsset) {
        final f = await _resolveAssetToTempFile(_selectedGift!.imagePath, 'gift_$orderId.jpg');
        if (f != null) files.add(XFile(f.path));
      } else if (File(_selectedGift!.imagePath).existsSync()) {
        files.add(XFile(_selectedGift!.imagePath));
      }
    }

    if (files.isNotEmpty) {
      await Share.shareXFiles(files, text: msg);
      return;
    }

    if (await canLaunchUrl(waUri)) {
      await launchUrl(waUri, mode: LaunchMode.externalApplication);
    } else {
      _showSnack('تعذر فتح واتساب مباشرة.');
    }
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _promptAdminCode() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('لوحة التحكم'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          obscureText: true,
          decoration: const InputDecoration(hintText: 'أدخل الرمز السري'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('دخول')),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim() == _adminCode) {
      setState(() {
        _isAdminUnlocked = true;
        _tabIndex = 2;
      });
    } else if (ok == true) {
      _showSnack('الرمز غير صحيح.');
    }
  }

  Widget _buildGiftImage(GiftItem item, {double? height}) {
    if (item.isAsset) {
      return Image.asset(item.imagePath, height: height, width: double.infinity, fit: BoxFit.cover);
    }
    final file = File(item.imagePath);
    if (file.existsSync()) {
      return Image.file(file, height: height, width: double.infinity, fit: BoxFit.cover);
    }
    return Container(height: height, color: const Color(0xFFF3ECE1), child: const Icon(Icons.image_not_supported));
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['الكل', ...{for (final g in _gifts) g.category}];
    final filtered = _selectedCategory == 'الكل'
        ? _gifts
        : _gifts.where((g) => g.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('✦ دار الهدايا الفاخرة', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings_outlined),
            onPressed: _isAdminUnlocked ? () => setState(() => _tabIndex = 2) : _promptAdminCode,
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildGalleryTab(categories, filtered),
          _buildOrderTab(),
          _isAdminUnlocked ? _buildAdminTab() : const Center(child: Text('أدخل رمز لوحة التحكم 773331')),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) {
          if (i == 2 && !_isAdminUnlocked) {
            _promptAdminCode();
          } else {
            setState(() => _tabIndex = i);
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.card_giftcard), label: 'المعرض'),
          NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), label: 'الطلب'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'التحكم'),
        ],
      ),
    );
  }

  Widget _buildGalleryTab(List<String> categories, List<GiftItem> filtered) {
    return Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = categories[i];
              final selected = cat == _selectedCategory;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            },
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: filtered.length,
            itemBuilder: (_, i) {
              final item = filtered[i];
              return Card(
                color: Colors.white,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _buildGiftImage(item)),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _selectedGift = item;
                                  _tabIndex = 1;
                                });
                              },
                              child: const Text('اطلب الآن'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOrderTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_selectedGift != null)
          Card(
            color: Colors.white,
            child: ListTile(
              leading: SizedBox(width: 56, height: 56, child: _buildGiftImage(_selectedGift!)),
              title: Text(_selectedGift!.title),
              subtitle: const Text('الهدية المختارة'),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _selectedGift = null),
              ),
            ),
          ),
        const SizedBox(height: 12),
        TextField(controller: _customerNameCtrl, decoration: const InputDecoration(labelText: 'اسم العميل', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _customerPhoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم العميل', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _recipientNameCtrl, decoration: const InputDecoration(labelText: 'اسم المستلم', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _addressCtrl, decoration: const InputDecoration(labelText: 'العنوان', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _notesCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'ملاحظات / عبارة الإهداء', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () async {
            final p = await _pickAndCopyImage();
            if (p != null) setState(() => _customerPhotoPath = p);
          },
          icon: const Icon(Icons.photo_library),
          label: Text(_customerPhotoPath == null ? 'إرفاق صورة من الهاتف' : 'تم إرفاق صورة (تغيير)'),
        ),
        if (_customerPhotoPath != null && File(_customerPhotoPath!).existsSync()) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(File(_customerPhotoPath!), height: 140, fit: BoxFit.cover),
          ),
        ],
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _submitOrder,
          icon: const Icon(Icons.send),
          label: const Text('إرسال الطلب عبر واتساب'),
        ),
      ],
    );
  }

  Widget _buildAdminTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('إعدادات واتساب المتجر', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: TextField(controller: _whatsappCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(border: OutlineInputBorder()))),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () async {
                _whatsapp = _whatsappCtrl.text.trim();
                await _saveData();
                _showSnack('تم حفظ الرقم');
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
        const Divider(height: 28),
        const Text('إضافة هدية جديدة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        TextField(controller: _newGiftTitleCtrl, decoration: const InputDecoration(labelText: 'اسم الهدية', border: OutlineInputBorder())),
        const SizedBox(height: 8),
        TextField(controller: _newGiftCatCtrl, decoration: const InputDecoration(labelText: 'التصنيف', border: OutlineInputBorder())),
        const SizedBox(height: 8),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: () async {
                final p = await _pickAndCopyImage();
                if (p != null) setState(() => _newGiftPhotoPath = p);
              },
              icon: const Icon(Icons.add_photo_alternate),
              label: Text(_newGiftPhotoPath == null ? 'اختر صورة' : 'تم اختيار الصورة'),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: () async {
                if (_newGiftTitleCtrl.text.trim().isEmpty || _newGiftPhotoPath == null) {
                  _showSnack('أدخل الاسم واختر صورة');
                  return;
                }
                _gifts.insert(
                  0,
                  GiftItem(
                    id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                    title: _newGiftTitleCtrl.text.trim(),
                    category: _newGiftCatCtrl.text.trim().isEmpty ? 'هدايا' : _newGiftCatCtrl.text.trim(),
                    imagePath: _newGiftPhotoPath!,
                    isAsset: false,
                  ),
                );
                _newGiftTitleCtrl.clear();
                _newGiftPhotoPath = null;
                await _saveData();
                setState(() {});
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
        const Divider(height: 28),
        const Text('إدارة الصور الحالية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ..._gifts.map((g) => ListTile(
              leading: SizedBox(width: 48, height: 48, child: _buildGiftImage(g)),
              title: Text(g.title),
              subtitle: Text(g.category),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () async {
                  _gifts.removeWhere((item) => item.id == g.id);
                  await _saveData();
                  setState(() {});
                },
              ),
            )),
        const Divider(height: 28),
        const Text('الطلبات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ..._orders.map((o) => Card(
              color: Colors.white,
              child: ListTile(
                title: Text('${o.orderId} - ${o.customerName}'),
                subtitle: Text('المستلم: ${o.recipientName} | الهدية: ${o.giftTitle}'),
                trailing: DropdownButton<String>(
                  value: o.status,
                  items: const ['جديد', 'قيد التجهيز', 'تم التوصيل', 'ملغي']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (val) async {
                    if (val == null) return;
                    o.status = val;
                    await _saveData();
                    setState(() {});
                  },
                ),
              ),
            )),
      ],
    );
  }
}
