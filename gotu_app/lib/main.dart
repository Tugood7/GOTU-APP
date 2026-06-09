import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

String formatRupiah(double value) {
  String str = value.toInt().toString();
  RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
  String formatted = str.replaceAllMapped(reg, (Match m) => '${m[1]}.');
  return 'Rp $formatted';
}

void main() {
  runApp(const GoTuCustomerApp());
}

class GoTuCustomerApp extends StatefulWidget {
  const GoTuCustomerApp({super.key});

  @override
  State<GoTuCustomerApp> createState() => _GoTuCustomerAppState();
}

class _GoTuCustomerAppState extends State<GoTuCustomerApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoTu Pelanggan',
      themeMode: _themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          primary: const Color(0xFF0D9488),
          secondary: const Color(0xFFF59E0B),
          surface: const Color(0xFFF8FAFC),
        ),
        useMaterial3: true,
        fontFamily: 'Outfit',
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          primary: const Color(0xFF0D9488),
          secondary: const Color(0xFFF59E0B),
          brightness: Brightness.dark,
          surface: const Color(0xFF0B0F19),
        ),
        useMaterial3: true,
        fontFamily: 'Outfit',
      ),
      home: WelcomeOnboardingPage(
        themeMode: _themeMode,
        onToggleTheme: _toggleTheme,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

class WelcomeOnboardingPage extends StatelessWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const WelcomeOnboardingPage({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09A53E), // Rich GoTu Green color
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            // Gotu Logo / Text
            const Text(
              'Gotu',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Outfit',
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 16),
            // Subtitle
            const Text(
              'Semua Kebutuhan\nRumah Anda,\nDalam Satu Aplikasi',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'Outfit',
                height: 1.3,
              ),
            ),
            const Spacer(),
            // Worker image
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                alignment: Alignment.bottomCenter,
                child: Image.asset(
                  'assets/images/welcome_worker.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Start Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) => MainLayoutPage(
                          themeMode: themeMode,
                          onToggleTheme: onToggleTheme,
                        ),
                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          return FadeTransition(opacity: animation, child: child);
                        },
                        transitionDuration: const Duration(milliseconds: 600),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF09A53E),
                    elevation: 4,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Mulai Sekarang',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MainLayoutPage extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const MainLayoutPage({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  State<MainLayoutPage> createState() => _MainLayoutPageState();
}

class _MainLayoutPageState extends State<MainLayoutPage> {
  int _currentIndex = 0;
  double _walletBalance = 150000;
  String _userName = 'Bagus Fikri';
  List<Map<String, dynamic>> _orders = [
    {
      'id': 'GT-849302',
      'category': 'elektronik',
      'serviceName': 'Servis Elektronik',
      'subServiceName': 'Cuci AC (1/2 - 2 PK)',
      'price': 65000,
      'total': 67000,
      'address': 'Jl. Merdeka No. 45, Jakarta Pusat',
      'date': '3 hari yang lalu',
      'status': 'Selesai',
      'mitra': 'Budi Santoso',
      'mitraAvatar': '👨‍🔧'
    }
  ];

  void _addOrder(Map<String, dynamic> newOrder) {
    setState(() {
      if (newOrder['paymentMethod'] == 'gotupay') {
        _walletBalance -= newOrder['total'];
      }
      _orders.insert(0, newOrder);
      _currentIndex = 1; // Redirect to Activity tab
    });
    
    // Simulate auto progression since local in-memory
    _simulateOrderProgression(newOrder['id']);
  }

  void _simulateOrderProgression(String orderId) {
    Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      _updateStatus(orderId, 'Menuju Lokasi');
      _showSnackbar('Teknisi sedang menuju lokasi Anda!');
      
      Timer(const Duration(seconds: 8), () {
        if (!mounted) return;
        _updateStatus(orderId, 'Sedang Bekerja');
        _showSnackbar('Teknisi mulai melakukan pengerjaan.');
        
        Timer(const Duration(seconds: 10), () {
          if (!mounted) return;
          _updateStatus(orderId, 'Selesai');
          _showSnackbar('Pekerjaan selesai! Terima kasih.');
        });
      });
    });
  }

  void _updateStatus(String orderId, String status) {
    setState(() {
      for (var order in _orders) {
        if (order['id'] == orderId) {
          order['status'] = status;
        }
      }
    });
  }

  void _showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0D9488),
      ),
    );
  }

  void _showQrisTopUpModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QrisTopUpModal(
        onTopUpSuccess: (amount) {
          setState(() {
            _walletBalance += amount;
          });
          _showSnackbar('Top Up Berhasil! ${formatRupiah(amount)} ditambahkan.');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      HomeTab(
        walletBalance: _walletBalance,
        userName: _userName,
        onTopUp: () => _showQrisTopUpModal(context),
        onSelectCategory: (catId) {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => BookingModal(
              categoryId: catId,
              walletBalance: _walletBalance,
              onSubmit: _addOrder,
              onTopUp: () => _showQrisTopUpModal(context),
            ),
          );
        },
        themeMode: widget.themeMode,
        onToggleTheme: widget.onToggleTheme,
      ),
      ActivityTab(orders: _orders),
      ChatTab(orders: _orders),
      AccountTab(
        walletBalance: _walletBalance,
        userName: _userName,
        onNameChanged: (newName) {
          setState(() {
            _userName = newName;
          });
        },
        onTopUp: () => _showQrisTopUpModal(context),
        themeMode: widget.themeMode,
        onToggleTheme: widget.onToggleTheme,
      ),
    ];

    return Scaffold(
      body: SafeArea(child: tabs[_currentIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0D9488),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_outlined), activeIcon: Icon(Icons.assignment), label: 'Aktivitas'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), activeIcon: Icon(Icons.chat_bubble), label: 'Pesan'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

// ==================== TABS & MODALS ====================

class HomeTab extends StatelessWidget {
  final double walletBalance;
  final String userName;
  final VoidCallback onTopUp;
  final Function(String) onSelectCategory;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const HomeTab({
    super.key,
    required this.walletBalance,
    required this.userName,
    required this.onTopUp,
    required this.onSelectCategory,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Halo, $userName!', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const Text('Cari tukang atau jasa terbaik di sini', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode, color: Theme.of(context).colorScheme.primary),
                    onPressed: onToggleTheme,
                  ),
                  IconButton(
                    icon: const Badge(child: Icon(Icons.notifications_outlined)),
                    onPressed: () {},
                  ),
                ],
              )
            ],
          ),
          const SizedBox(height: 20),

          // GoTuPay Wallet
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.teal.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.account_balance_wallet, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text('GOTUPAY BALANCE', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      formatRupiah(walletBalance),
                      style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: onTopUp,
                  style: ElevatedButton.styleFrom(
                    foregroundColor: const Color(0xFF0F766E),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('+ Top Up'),
                )
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Categories Grid
          const Text('Layanan GoTu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _buildElektronikCard(context),
              _buildCleaningCard(context, isDark),
              _buildTukangCard(context),
              _buildKendaraanCard(context),
            ],
          ),
          const SizedBox(height: 24),

          // Trust Badge
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.teal.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.teal.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.security, color: Color(0xFF0D9488), size: 36),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Jaminan Layanan Aman', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F766E))),
                      SizedBox(height: 2),
                      Text('Setiap transaksi dilindungi asuransi layanan & garansi pengerjaan 7 hari.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Rekomendasi Mitra
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Rekomendasi Mitra Terdekat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text('Lihat Semua', style: TextStyle(fontSize: 12, color: Color(0xFF0D9488), fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 170,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildPartnerCard(context, 'Budi Santoso', 'Servis AC & Elektronik', '4.9', '120 order', '1.2 km', '👨‍🔧', 'elektronik'),
                _buildPartnerCard(context, 'Siti Aminah', 'Cleaning Specialist', '4.8', '85 order', '0.8 km', '👩‍🔧', 'cleaning'),
                _buildPartnerCard(context, 'Joni Iskandar', 'Tukang Harian & Pipa', '4.7', '64 order', '2.5 km', '👨‍🔧', 'tukang'),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildElektronikCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F766E), Color(0xFF0891B2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0891B2).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onSelectCategory('elektronik'),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.electrical_services_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Servis Elektronik',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 13,
                        fontFamily: 'Outfit',
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'AC, Kulkas, dll',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCleaningCard(BuildContext context, bool isDark) {
    final bgColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFF0FDF4);
    final borderColor = isDark ? const Color(0xFF15803D).withOpacity(0.4) : const Color(0xFFBBF7D0);
    final badgeBg = isDark ? const Color(0xFF14532D) : const Color(0xFFDCFCE7);
    final badgeText = isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onSelectCategory('cleaning'),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A).withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.cleaning_services_rounded,
                    color: Color(0xFF16A34A),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Bersih-Bersih',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF14532D),
                          fontSize: 13,
                          fontFamily: 'Outfit',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Populer',
                          style: TextStyle(
                            color: badgeText,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Outfit',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTukangCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFFEA580C), Color(0xFFF59E0B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEA580C).withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onSelectCategory('tukang'),
          borderRadius: BorderRadius.circular(18),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                Positioned(
                  bottom: -15,
                  right: -15,
                  child: Icon(
                    Icons.handyman_rounded,
                    size: 75,
                    color: Colors.white.withOpacity(0.18),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tukang\nHarian',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.2,
                          fontFamily: 'Outfit',
                        ),
                      ),
                      Row(
                        children: const [
                          Icon(Icons.star, color: Colors.white, size: 10),
                          SizedBox(width: 4),
                          Text(
                            'Ahli Sipil',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Outfit',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKendaraanCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFF6366F1).withOpacity(0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF312E81).withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onSelectCategory('kendaraan'),
          borderRadius: BorderRadius.circular(18),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                const Positioned(
                  top: 10,
                  right: 10,
                  child: Icon(
                    Icons.directions_car_rounded,
                    color: Color(0xFF60A5FA),
                    size: 24,
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF97316),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      '24 Jam',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  bottom: 12,
                  left: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Servis Kendaraan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 12,
                          fontFamily: 'Outfit',
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Motor & Mobil',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 9,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPartnerCard(
    BuildContext context,
    String name,
    String specialty,
    String rating,
    String orders,
    String distance,
    String avatar,
    String categoryId,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: 220,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF334155) : Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: () => onSelectCategory(categoryId),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.teal.withOpacity(0.1),
                    child: Text(avatar, style: const TextStyle(fontSize: 20)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          specialty,
                          style: const TextStyle(color: Colors.grey, fontSize: 10),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  )
                ],
              ),
              const Spacer(),
              const Divider(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text(rating, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      const SizedBox(width: 2),
                      Text('($orders)', style: const TextStyle(color: Colors.grey, fontSize: 9)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      distance,
                      style: const TextStyle(color: Color(0xFF0D9488), fontWeight: FontWeight.bold, fontSize: 10),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                height: 28,
                child: ElevatedButton(
                  onPressed: () => onSelectCategory(categoryId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D9488),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Pesan Sekarang', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class BookingModal extends StatefulWidget {
  final String categoryId;
  final double walletBalance;
  final Function(Map<String, dynamic>) onSubmit;
  final VoidCallback onTopUp;

  const BookingModal({
    super.key,
    required this.categoryId,
    required this.walletBalance,
    required this.onSubmit,
    required this.onTopUp,
  });

  @override
  State<BookingModal> createState() => _BookingModalState();
}

class _BookingModalState extends State<BookingModal> {
  int _step = 1;
  Map<String, dynamic>? _selectedSubService;
  final TextEditingController _addressController = TextEditingController(text: 'Jl. Merdeka No. 45, Jakarta Pusat');
  String _selectedDate = 'Hari ini';
  String _selectedTime = '10:00 - 12:00 (Pagi)';
  String _paymentMethod = 'gotupay';

  final Map<String, List<Map<String, dynamic>>> _subServices = {
    'elektronik': [
      {'id': 'ac-cuci', 'name': 'Cuci AC (1/2 - 2 PK)', 'price': 65000, 'desc': 'Pembersihan AC standar agar dingin & hemat listrik.'},
      {'id': 'ac-reparasi', 'name': 'Reparasi AC Dingin/Bocor', 'price': 130000, 'desc': 'Pengecekan freon & perbaikan mesin.'},
    ],
    'cleaning': [
      {'id': 'clean-standard', 'name': 'Sapu & Pel Rumah Standard', 'price': 50000, 'desc': 'Menyapu & mengepel ruangan.'},
      {'id': 'clean-bathroom', 'name': 'Pembersihan Kamar Mandi', 'price': 65000, 'desc': 'Kerak kamar mandi dibersihkan.'},
    ],
    'tukang': [
      {'id': 'pipa-bocor', 'name': 'Perbaikan Pipa Air Bocor', 'price': 75000, 'desc': 'Mengganti pipa/sambungan rusak.'},
      {'id': 'listrik-lampu', 'name': 'Pemasangan Lampu & Listrik', 'price': 45000, 'desc': 'Perbaikan stopkontak / pasang lampu.'},
    ],
    'kendaraan': [
      {'id': 'cuci-motor', 'name': 'Cuci Motor Premium', 'price': 25000, 'desc': 'Pembersihan motor & wax mengkilap.'},
      {'id': 'cuci-mobil', 'name': 'Cuci Mobil Hidrolik Salju', 'price': 60000, 'desc': 'Cuci body luar & vakum kabin.'},
    ]
  };

  @override
  void initState() {
    super.initState();
    _selectedSubService = _subServices[widget.categoryId]?[0];
  }

  @override
  Widget build(BuildContext context) {
    final list = _subServices[widget.categoryId] ?? [];
    const appFee = 2000;
    final subTotal = _selectedSubService?['price'] ?? 0;
    final totalPay = subTotal + appFee;
    final isBalanceEnough = widget.walletBalance >= totalPay;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _step == 4 ? 'Mencari Teknisi...' : 'Detail Pemesanan (Langkah $_step dari 3)',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              if (_step < 4)
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                )
            ],
          ),
          const Divider(),
          const SizedBox(height: 10),

          // STEP 1: Sub-service & Address
          if (_step == 1) ...[
            const Text('Pilih Layanan:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...list.map((sub) => RadioListTile<Map<String, dynamic>>(
              value: sub,
              groupValue: _selectedSubService,
              title: Text(sub['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(sub['desc'], style: const TextStyle(fontSize: 12)),
              secondary: Text(formatRupiah((sub['price'] as num).toDouble()), style: const TextStyle(color: Color(0xFF0D9488), fontWeight: FontWeight.bold)),
              onChanged: (val) => setState(() => _selectedSubService = val),
            )),
            const SizedBox(height: 16),
            const Text('Tentukan Lokasi Anda:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            LiveGpsMapWidget(
              onLocationFetched: (lat, lon, address) {
                setState(() {
                  _addressController.text = address;
                });
              },
            ),
            const SizedBox(height: 12),
            const Text('Alamat Lengkap:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: _addressController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.location_on, color: Colors.teal),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ],

          // STEP 2: Date & Time Picker
          if (_step == 2) ...[
            const Text('Pilih Hari:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: ['Hari ini', 'Besok', 'Lusa'].map((d) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: Text(d),
                    selected: _selectedDate == d,
                    onSelected: (selected) => setState(() => _selectedDate = d),
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Pilih Jam Kedatangan:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...['08:00 - 10:00 (Pagi)', '10:00 - 12:00 (Siang)', '13:00 - 15:00 (Siang)'].map((t) => RadioListTile<String>(
              value: t,
              groupValue: _selectedTime,
              title: Text(t, style: const TextStyle(fontSize: 13)),
              onChanged: (val) => setState(() => _selectedTime = val!),
            )),
          ],

          // STEP 3: Invoice & Payment Options
          if (_step == 3) ...[
            const Text('Rincian Pembayaran:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_selectedSubService?['name'] ?? ''),
                Text(formatRupiah(subTotal.toDouble())),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Biaya Penanganan GoTu'),
                Text(formatRupiah(appFee.toDouble())),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Bayar', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(formatRupiah(totalPay.toDouble()), style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Metode Pembayaran:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            RadioListTile<String>(
              value: 'gotupay',
              groupValue: _paymentMethod,
              title: const Text('GoTuPay Wallet'),
              subtitle: Text('Saldo Anda: ${formatRupiah(widget.walletBalance)}'),
              secondary: !isBalanceEnough ? TextButton(onPressed: widget.onTopUp, child: const Text('Top Up')) : null,
              onChanged: (val) => setState(() => _paymentMethod = val!),
            ),
            RadioListTile<String>(
              value: 'cash',
              groupValue: _paymentMethod,
              title: const Text('Bayar Tunai (Cash)'),
              subtitle: const Text('Bayar ke teknisi setelah selesai bekerja'),
              onChanged: (val) => setState(() => _paymentMethod = val!),
            ),
          ],

          // STEP 4: Radar searching
          if (_step == 4) ...[
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40.0),
                child: Column(
                  children: [
                    CircularProgressIndicator(color: Color(0xFF0D9488)),
                    SizedBox(height: 20),
                    Text('Mencari teknisi terdekat untuk Anda...', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            )
          ],

          // Buttons
          if (_step < 4) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                if (_step > 1)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _step--),
                      child: const Text('Kembali'),
                    ),
                  ),
                if (_step > 1) const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_step == 3) {
                        if (_paymentMethod == 'gotupay' && !isBalanceEnough) {
                          widget.onTopUp();
                        } else {
                          setState(() => _step = 4);
                          // Complete simulation
                          Timer(const Duration(seconds: 4), () {
                            Navigator.pop(context);
                            widget.onSubmit({
                              'id': 'GT-${100000 + (DateTime.now().millisecond * 7) % 900000}',
                              'category': widget.categoryId,
                              'serviceName': widget.categoryId == 'elektronik' ? 'Servis Elektronik' : 'Layanan Jasa',
                              'subServiceName': _selectedSubService?['name'],
                              'price': subTotal,
                              'total': totalPay,
                              'address': _addressController.text,
                              'date': _selectedDate,
                              'status': 'Mencari Mitra',
                              'paymentMethod': _paymentMethod,
                              'mitra': 'Budi Santoso',
                              'mitraAvatar': '👨‍🔧'
                            });
                          });
                        }
                      } else {
                        setState(() => _step++);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D9488),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_step == 3 ? 'Pesan & Bayar' : 'Lanjut'),
                  ),
                )
              ],
            )
          ]
        ],
      ),
    );
  }
}

class ActivityTab extends StatelessWidget {
  final List<Map<String, dynamic>> orders;

  const ActivityTab({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    final ongoing = orders.where((o) => o['status'] != 'Selesai' && o['status'] != 'Dibatalkan').toList();
    final past = orders.where((o) => o['status'] == 'Selesai' || o['status'] == 'Dibatalkan').toList();

    return DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Aktivitas Saya', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          const TabBar(
            labelColor: Color(0xFF0D9488),
            indicatorColor: Color(0xFF0D9488),
            tabs: [
              Tab(text: 'Pesanan Aktif'),
              Tab(text: 'Riwayat Transaksi'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildOrderList(ongoing, true),
                _buildOrderList(past, false),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildOrderList(List<Map<String, dynamic>> list, bool isOngoing) {
    if (list.isEmpty) {
      return const Center(child: Text('Tidak ada pesanan.', style: TextStyle(color: Colors.grey)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final order = list[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(order['subServiceName'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: order['status'] == 'Selesai' ? Colors.green.shade50 : Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        order['status'] ?? '',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: order['status'] == 'Selesai' ? Colors.green : Colors.amber.shade800,
                        ),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Text('Total: ${formatRupiah((order['total'] as num).toDouble())}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Alamat: ${order['address']}', style: const TextStyle(fontSize: 12, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                if (order['status'] != 'Mencari Mitra') ...[
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(order['mitraAvatar'] ?? '👨‍🔧', style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 8),
                          Text(order['mitra'] ?? '', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.chat_bubble_outline, size: 18, color: Colors.teal),
                        onPressed: () {},
                      )
                    ],
                  )
                ]
              ],
            ),
          ),
        );
      },
    );
  }
}

class ChatTab extends StatelessWidget {
  final List<Map<String, dynamic>> orders;
  const ChatTab({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Chat Simulator Terintegrasi'));
  }
}

class AccountTab extends StatelessWidget {
  final double walletBalance;
  final String userName;
  final Function(String) onNameChanged;
  final VoidCallback onTopUp;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const AccountTab({
    super.key,
    required this.walletBalance,
    required this.userName,
    required this.onNameChanged,
    required this.onTopUp,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: const Text('🦊', style: TextStyle(fontSize: 30)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          userName,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 18, color: Colors.grey),
                          onPressed: () {
                            _showEditNameDialog(context);
                          },
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                    const Text('+62 812-3456-7890', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 30),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: isDark ? const Color(0xFF334155) : Colors.grey.shade200),
            ),
            child: ListTile(
              title: const Text('GoTuPay Wallet', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Saldo: ${formatRupiah(walletBalance)}'),
              trailing: ElevatedButton(
                onPressed: onTopUp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Top Up'),
              ),
            ),
          ),
          const Divider(height: 32),
          ListTile(
            leading: Icon(themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode, color: Theme.of(context).colorScheme.primary),
            title: const Text('Mode Gelap (Dark Mode)'),
            trailing: Switch(
              value: themeMode == ThemeMode.dark,
              onChanged: (value) => onToggleTheme(),
            ),
          ),
          const ListTile(
            leading: Icon(Icons.security, color: Colors.grey),
            title: Text('Keamanan Akun'),
            trailing: Icon(Icons.chevron_right),
          ),
          const ListTile(
            leading: Icon(Icons.help_center, color: Colors.grey),
            title: Text('Pusat Bantuan'),
            trailing: Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  void _showEditNameDialog(BuildContext context) {
    final controller = TextEditingController(text: userName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ubah Nama Pengguna'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Nama Lengkap',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  onNameChanged(controller.text.trim());
                }
                Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }
}

class MapGridPainter extends CustomPainter {
  final bool isDark;

  MapGridPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark ? const Color(0xFF334155) : Colors.white
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(0, size.height * 0.3), Offset(size.width, size.height * 0.3), paint);
    canvas.drawLine(Offset(0, size.height * 0.7), Offset(size.width, size.height * 0.7), paint);
    canvas.drawLine(Offset(size.width * 0.3, 0), Offset(size.width * 0.3, size.height), paint);
    canvas.drawLine(Offset(size.width * 0.8, 0), Offset(size.width * 0.8, size.height), paint);

    final parkPaint = Paint()
      ..color = isDark ? const Color(0x2022C55E) : const Color(0xFFC8E6C9)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.4, size.height * 0.1, size.width * 0.3, size.height * 0.5),
        const Radius.circular(8),
      ),
      parkPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==================== NEW COMPONENTS ====================

class QrisTopUpModal extends StatefulWidget {
  final Function(double) onTopUpSuccess;

  const QrisTopUpModal({super.key, required this.onTopUpSuccess});

  @override
  State<QrisTopUpModal> createState() => _QrisTopUpModalState();
}

class _QrisTopUpModalState extends State<QrisTopUpModal> {
  int _step = 1; // 1: Select Amount, 2: Show QRIS, 3: Success
  double _selectedAmount = 50000;
  final TextEditingController _customController = TextEditingController();
  bool _isCustom = false;

  final List<double> _presets = [20000, 50000, 100000, 200000];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _step == 1
                    ? 'Top Up GoTuPay'
                    : _step == 2
                        ? 'Bayar dengan QRIS'
                        : 'Top Up Sukses!',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              if (_step < 3)
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                )
            ],
          ),
          const Divider(),
          const SizedBox(height: 12),
          
          if (_step == 1) ...[
            const Text('Pilih Nominal Top Up:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.2,
              children: _presets.map((amt) {
                final isSelected = !_isCustom && _selectedAmount == amt;
                return InkWell(
                  onTap: () {
                    setState(() {
                      _isCustom = false;
                      _selectedAmount = amt;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF0D9488)
                          : isDark
                              ? const Color(0xFF1E293B)
                              : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF0D9488)
                            : isDark
                                ? const Color(0xFF334155)
                                : Colors.grey.shade300,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      formatRupiah(amt),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : isDark
                                ? Colors.white
                                : Colors.black87,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Atau Masukkan Nominal Kustom:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: _customController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixText: 'Rp ',
                hintText: 'Min. Rp 10.000',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              onTap: () {
                setState(() {
                  _isCustom = true;
                });
              },
              onChanged: (val) {
                final parsed = double.tryParse(val) ?? 0;
                setState(() {
                  _selectedAmount = parsed;
                });
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  if (_isCustom) {
                    final parsed = double.tryParse(_customController.text) ?? 0;
                    if (parsed < 10000) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Minimal top up adalah Rp 10.000'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                    _selectedAmount = parsed;
                  }
                  setState(() {
                    _step = 2;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D9488),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Lanjut Pembayaran', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
          
          if (_step == 2) ...[
            Center(
              child: Column(
                children: [
                  Container(
                    width: 250,
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'qris',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              color: const Color(0xFFEF4444),
                              child: const Text(
                                'GPN',
                                style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  Container(
                    width: 250,
                    height: 250,
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: CustomPaint(
                      painter: QrisCodePainter(),
                    ),
                  ),
                  Container(
                    width: 250,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'GOTU INDONESIA',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'NMID: ID1020304050607',
                          style: TextStyle(fontSize: 8, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nominal: ${formatRupiah(_selectedAmount)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0D9488)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pindai QRIS di atas untuk melakukan top up secara instan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _step = 3;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D9488),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Simulasi Bayar Sukses', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          if (_step == 3) ...[
            Center(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check, size: 48, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Top Up Berhasil!',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Saldo ${formatRupiah(_selectedAmount)} berhasil ditambahkan.',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onTopUpSuccess(_selectedAmount);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Selesai', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ]
        ],
      ),
    );
  }
}

class QrisCodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    
    // Finder patterns
    canvas.drawRect(const Rect.fromLTWH(0, 0, 45, 45), paint);
    canvas.drawRect(const Rect.fromLTWH(8, 8, 29, 29), Paint()..color = Colors.white);
    canvas.drawRect(const Rect.fromLTWH(14, 14, 17, 17), paint);
    
    canvas.drawRect(Rect.fromLTWH(size.width - 45, 0, 45, 45), paint);
    canvas.drawRect(Rect.fromLTWH(size.width - 37, 8, 29, 29), Paint()..color = Colors.white);
    canvas.drawRect(Rect.fromLTWH(size.width - 31, 14, 17, 17), paint);
    
    canvas.drawRect(Rect.fromLTWH(0, size.height - 45, 45, 45), paint);
    canvas.drawRect(Rect.fromLTWH(8, size.height - 37, 29, 29), Paint()..color = Colors.white);
    canvas.drawRect(Rect.fromLTWH(14, size.height - 31, 17, 17), paint);
    
    int cols = 23;
    double w = size.width / cols;
    double h = size.height / cols;
    
    for (int i = 0; i < cols; i++) {
      for (int j = 0; j < cols; j++) {
        if ((i < 6 && j < 6) || (i > cols - 7 && j < 6) || (i < 6 && j > cols - 7)) {
          continue;
        }
        int val = (i * 37 + j * 97 + 42) % 100;
        if (val > 48) {
          canvas.drawRect(Rect.fromLTWH(i * w, j * h, w, h), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LiveGpsMapWidget extends StatefulWidget {
  final Function(double lat, double lon, String address) onLocationFetched;

  const LiveGpsMapWidget({super.key, required this.onLocationFetched});

  @override
  State<LiveGpsMapWidget> createState() => _LiveGpsMapWidgetState();
}

class _LiveGpsMapWidgetState extends State<LiveGpsMapWidget> {
  double? _latitude;
  double? _longitude;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<Position?> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Layanan GPS dinonaktifkan. Aktifkan GPS perangkat Anda.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi ditolak permanen. Buka pengaturan browser.');
    }

    // Use LocationSettings (non-deprecated API) for high accuracy
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  Future<String> _reverseGeocode(double lat, double lon) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lon&zoom=18&addressdetails=1',
      );
      final response = await http
          .get(url, headers: {'User-Agent': 'GoTuApp/1.0'})
          .timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final addr = data['address'] as Map<String, dynamic>?;
        if (addr != null) {
          final parts = <String>[];
          if (addr['road'] != null) parts.add(addr['road']);
          if (addr['suburb'] != null) parts.add(addr['suburb']);
          if (addr['city'] != null) parts.add(addr['city']);
          if (addr['state'] != null) parts.add(addr['state']);
          if (parts.isNotEmpty) return parts.join(', ');
        }
        return data['display_name'] ?? 'Koordinat: $lat, $lon';
      }
    } catch (e) {
      debugPrint('Geocoding error: $e');
    }
    return 'Koordinat: ${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)}';
  }

  Future<void> _fetchLocation() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    double lat;
    double lon;

    try {
      final pos = await _determinePosition();
      if (pos == null) throw Exception('GPS mengembalikan null.');
      lat = pos.latitude;
      lon = pos.longitude;
    } catch (e) {
      // Graceful fallback: Jakarta Pusat
      debugPrint('GPS gagal, pakai fallback Jakarta: $e');
      lat = -6.2088;
      lon = 106.8456;
    }

    final addr = await _reverseGeocode(lat, lon);

    if (!mounted) return;
    setState(() {
      _latitude = lat;
      _longitude = lon;
      _isLoading = false;
    });
    widget.onLocationFetched(lat, lon, addr);
  }

  // Returns fractional OSM tile X for a longitude
  double _lonToTileX(double lon, int z) =>
      (lon + 180.0) / 360.0 * pow(2.0, z);

  // Returns fractional OSM tile Y for a latitude (Mercator)
  double _latToTileY(double lat, int z) {
    final latRad = lat * pi / 180.0;
    return (1.0 - log(tan(latRad) + 1.0 / cos(latRad)) / pi) / 2.0 * pow(2.0, z);
  }

  Widget _buildTile(int x, int y, int z) {
    final maxTile = pow(2, z).toInt();
    final nx = x.clamp(0, maxTile - 1);
    final ny = y.clamp(0, maxTile - 1);
    return Image.network(
      'https://tile.openstreetmap.org/$z/$nx/$ny.png',
      width: 256,
      height: 256,
      fit: BoxFit.fill,
      headers: const {'User-Agent': 'GoTuApp/1.0'},
      loadingBuilder: (ctx, child, progress) {
        if (progress == null) return child;
        return Container(
          width: 256,
          height: 256,
          color: const Color(0xFFE8EEE4),
        );
      },
      errorBuilder: (ctx, err, st) => Container(
        width: 256,
        height: 256,
        color: Colors.grey.shade200,
        child: const Icon(Icons.map_outlined, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
        ),
        alignment: Alignment.center,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0D9488)),
            ),
            SizedBox(height: 12),
            Text('Mengakses GPS & Peta...', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      );
    }

    if (_errorMessage != null && _latitude == null) {
      return Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 28),
            const SizedBox(height: 8),
            Text(
              'Gagal memuat GPS: $_errorMessage',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _fetchLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D9488),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text('Coba Lagi', style: TextStyle(fontSize: 11)),
            ),
          ],
        ),
      );
    }

    const int zoom = 16;
    const double tileSize = 256.0;
    final double fx = _lonToTileX(_longitude!, zoom);
    final double fy = _latToTileY(_latitude!, zoom);

    final int cx = fx.floor();
    final int cy = fy.floor();

    final double dx = (fx - cx) * tileSize;
    final double dy = (fy - cy) * tileSize;

    final double userGridX = tileSize + dx;
    final double userGridY = tileSize + dy;

    return Container(
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : Colors.grey.shade300,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double cw = constraints.maxWidth;
          final double ch = constraints.maxHeight;

          final double offsetX = cw / 2 - userGridX;
          final double offsetY = ch / 2 - userGridY;

          return ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Stack(
              children: [
                Positioned(
                  left: offsetX,
                  top: offsetY,
                  child: SizedBox(
                    width: tileSize * 3,
                    height: tileSize * 3,
                    child: Column(
                      children: [
                        Row(children: [
                          _buildTile(cx - 1, cy - 1, zoom),
                          _buildTile(cx,     cy - 1, zoom),
                          _buildTile(cx + 1, cy - 1, zoom),
                        ]),
                        Row(children: [
                          _buildTile(cx - 1, cy, zoom),
                          _buildTile(cx,     cy, zoom),
                          _buildTile(cx + 1, cy, zoom),
                        ]),
                        Row(children: [
                          _buildTile(cx - 1, cy + 1, zoom),
                          _buildTile(cx,     cy + 1, zoom),
                          _buildTile(cx + 1, cy + 1, zoom),
                        ]),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: cw / 2 - 20,
                  top:  ch / 2 - 20,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blueAccent.withOpacity(0.18),
                      border: Border.all(
                        color: Colors.blueAccent.withOpacity(0.55),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: cw / 2 - 14,
                  top:  ch / 2 - 36,
                  child: Icon(Icons.location_pin, color: Colors.red.shade600, size: 36),
                ),
                Positioned(
                  left: cw / 2 - 28,
                  top:  ch / 2 + 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
                    ),
                    child: const Text(
                      'Lokasi Anda',
                      style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 2,
                  left: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                    color: Colors.white.withOpacity(0.75),
                    child: const Text(
                      '© OpenStreetMap',
                      style: TextStyle(fontSize: 7, color: Colors.black87),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: FloatingActionButton.small(
                    heroTag: 'map_gps_refresh_btn',
                    onPressed: _fetchLocation,
                    backgroundColor: isDark ? const Color(0xFF334155) : Colors.white,
                    foregroundColor: const Color(0xFF0D9488),
                    elevation: 2,
                    child: const Icon(Icons.my_location, size: 18),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
