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
                        pageBuilder: (context, animation, secondaryAnimation) => LoginPage(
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

class LoginPage extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const LoginPage({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLoading = false;
  bool _showOtpOverlay = false;
  final List<TextEditingController> _otpControllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(4, (_) => FocusNode());
  int _countdown = 30;
  Timer? _countdownTimer;

  void _startTimer() {
    setState(() {
      _countdown = 30;
    });
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown == 0) {
        timer.cancel();
      } else {
        setState(() {
          _countdown--;
        });
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _phoneController.dispose();
    _nameController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _otpFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }


  void _requestOtp() {
    final phone = _phoneController.text.trim();
    if (phone.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nomor telepon tidak valid (min. 8 digit)'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() {
      _isLoading = true;
    });

    Timer(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _showOtpOverlay = true;
      });
      _startTimer();
    });
  }

  void _verifyOtp() {
    String otp = _otpControllers.map((c) => c.text).join();
    if (otp.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kode OTP harus 4 digit'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() => _isLoading = false);

      final enteredName = _nameController.text.trim();
      final finalName = enteredName.isNotEmpty ? enteredName : 'Pelanggan GoTu';
      final finalPhone = '+62 ${_phoneController.text.trim()}';

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MainLayoutPage(
            themeMode: widget.themeMode,
            onToggleTheme: widget.onToggleTheme,
            initialUserName: finalName,
            initialPhoneNumber: finalPhone,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'GoTu',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF09A53E),
                          fontFamily: 'Outfit',
                        ),
                      ),
                      IconButton(
                        icon: Icon(widget.themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode),
                        onPressed: widget.onToggleTheme,
                      )
                    ],
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    'Selamat Datang!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Outfit',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Masuk atau daftar untuk mulai memesan layanan kebersihan dan tukang terbaik.',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.grey.shade600,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Nama Lengkap', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'Masukkan nama Anda (misal: Bagus)',
                      prefixIcon: const Icon(Icons.person_outline, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Nomor Telepon', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      hintText: '8123456789',
                      prefixIcon: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          border: Border(right: BorderSide(color: isDark ? const Color(0xFF334155) : Colors.grey.shade300)),
                        ),
                        child: Text(
                          '+62',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _requestOtp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF09A53E),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _isLoading && !_showOtpOverlay
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text(
                              'Kirim Kode OTP',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, fontFamily: 'Outfit'),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showOtpOverlay)
            Container(
              color: Colors.black54,
              alignment: Alignment.center,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.88,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Verifikasi OTP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _showOtpOverlay = false),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 12),
                    Text(
                      'Kami telah mengirimkan kode OTP ke nomor +62 ${_phoneController.text}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(4, (index) => SizedBox(
                        width: 50,
                        height: 55,
                        child: TextField(
                          controller: _otpControllers[index],
                          focusNode: _otpFocusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          maxLength: 1,
                          decoration: InputDecoration(
                            counterText: '',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Color(0xFF09A53E), width: 2),
                            ),
                          ),
                          onChanged: (val) {
                            if (val.isNotEmpty) {
                              if (index < 3) {
                                _otpFocusNodes[index + 1].requestFocus();
                              } else {
                                _otpFocusNodes[index].unfocus();
                              }
                            } else {
                              if (index > 0) {
                                _otpFocusNodes[index - 1].requestFocus();
                              }
                            }
                          },
                        ),
                      )),
                    ),
                    const SizedBox(height: 14),
                    const Text('Simulasikan OTP: masukkan 1234 atau angka bebas', style: TextStyle(color: Colors.grey, fontSize: 10)),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _verifyOtp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF09A53E),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Verifikasi & Masuk', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Tidak menerima kode? ', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        _countdown > 0
                            ? Text('Kirim ulang ($_countdown detik)', style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold))
                            : TextButton(
                                onPressed: _startTimer,
                                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                                child: const Text(
                                  'Kirim Ulang',
                                  style: TextStyle(color: Color(0xFF09A53E), fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class MainLayoutPage extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final String? initialUserName;
  final String? initialPhoneNumber;

  const MainLayoutPage({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
    this.initialUserName,
    this.initialPhoneNumber,
  });

  @override
  State<MainLayoutPage> createState() => _MainLayoutPageState();
}

class _MainLayoutPageState extends State<MainLayoutPage> {
  static const String apiUrl = 'http://192.168.32.58:3000/api';

  int _currentIndex = 0;
  double _walletBalance = 150000;
  late String _userName;
  late String _phoneNumber;
  String? _activeChatMitra;
  final List<Map<String, dynamic>> _orders = [];
  final Map<String, String> _lastStatusMap = {};
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _userName = widget.initialUserName ?? 'Bagus Fikri';
    _phoneNumber = widget.initialPhoneNumber ?? '+62 812-3456-7890';
    _fetchData();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _fetchData();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchData() async {
    try {
      final responseOrders = await http.get(Uri.parse('$apiUrl/orders'));
      final responseWallet = await http.get(Uri.parse('$apiUrl/wallet'));

      if (responseOrders.statusCode == 200 && responseWallet.statusCode == 200) {
        final List<dynamic> ordersData = json.decode(responseOrders.body);
        final Map<String, dynamic> walletData = json.decode(responseWallet.body);

        if (mounted) {
          setState(() {
            _orders.clear();
            for (var o in ordersData) {
              final Map<String, dynamic> order = Map<String, dynamic>.from(o);
              _orders.add(order);

              // Check for status changes to show notifications
              final String id = order['id'];
              final String newStatus = order['status'];
              final String? oldStatus = _lastStatusMap[id];

              if (oldStatus != null && oldStatus != newStatus) {
                if (newStatus == 'Menuju Lokasi') {
                  _showSnackbar('Teknisi sedang menuju lokasi Anda!');
                } else if (newStatus == 'Sedang Bekerja') {
                  _showSnackbar('Teknisi mulai melakukan pengerjaan.');
                } else if (newStatus == 'Selesai') {
                  _showSnackbar('Pekerjaan selesai! Terima kasih.');
                }
              }
              _lastStatusMap[id] = newStatus;
            }
            _walletBalance = (walletData['customerBalance'] as num).toDouble();
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching data in Customer App: $e');
    }
  }

  Future<void> _addOrder(Map<String, dynamic> newOrder) async {
    try {
      final responseOrder = await http.post(
        Uri.parse('$apiUrl/orders'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(newOrder),
      );

      if (newOrder['paymentMethod'] == 'gotupay') {
        await http.post(
          Uri.parse('$apiUrl/wallet/customer/deduct'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'amount': newOrder['total']}),
        );
      }

      if (responseOrder.statusCode == 201) {
        if (mounted) {
          setState(() {
            _currentIndex = 1; // Redirect to Activity tab
          });
          _fetchData();
        }
      }
    } catch (e) {
      _showSnackbar('Gagal membuat pesanan.');
    }
  }

  Future<void> _cancelOrder(String orderId) async {
    try {
      final order = _orders.firstWhere((o) => o['id'] == orderId);
      final double total = (order['total'] as num).toDouble();
      final bool isGotuPay = order['paymentMethod'] == 'gotupay';

      final responseStatus = await http.patch(
        Uri.parse('$apiUrl/orders/$orderId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': 'Dibatalkan'}),
      );

      if (isGotuPay) {
        await http.post(
          Uri.parse('$apiUrl/wallet/customer/topup'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'amount': total}),
        );
      }

      if (responseStatus.statusCode == 200) {
        if (isGotuPay) {
          _showSnackbar('Pesanan dibatalkan. Refund saldo ${formatRupiah(total)} ditambahkan.');
        } else {
          _showSnackbar('Pesanan dibatalkan.');
        }
        _fetchData();
      }
    } catch (e) {
      _showSnackbar('Gagal membatalkan pesanan.');
    }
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
        onTopUpSuccess: (amount) async {
          try {
            final response = await http.post(
              Uri.parse('$apiUrl/wallet/customer/topup'),
              headers: {'Content-Type': 'application/json'},
              body: json.encode({'amount': amount}),
            );
            if (response.statusCode == 200) {
              _showSnackbar('Top Up Berhasil! ${formatRupiah(amount)} ditambahkan.');
              _fetchData();
            }
          } catch (e) {
            _showSnackbar('Top Up gagal diproses.');
          }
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
      ActivityTab(
        orders: _orders,
        onCancelOrder: _cancelOrder,
        onNavigateToChat: (mitraName) {
          setState(() {
            _activeChatMitra = mitraName;
            _currentIndex = 2; // Redirect to Chat tab
          });
        },
      ),
      ChatTab(
        orders: _orders,
        activeChatMitra: _activeChatMitra,
        onChatClosed: () {
          setState(() {
            _activeChatMitra = null;
          });
        },
      ),
      AccountTab(
        walletBalance: _walletBalance,
        userName: _userName,
        phoneNumber: _phoneNumber,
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
            // Clear active chat if navigating away from chat manually
            if (index != 2) {
              _activeChatMitra = null;
            }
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
  final Function(String) onCancelOrder;
  final Function(String) onNavigateToChat;

  const ActivityTab({
    super.key,
    required this.orders,
    required this.onCancelOrder,
    required this.onNavigateToChat,
  });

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
                _buildOrderList(context, ongoing, true),
                _buildOrderList(context, past, false),
              ],
            ),
          )
        ],
      ),
    );
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'Selesai':
        return Colors.green.shade50;
      case 'Dibatalkan':
        return Colors.red.shade50;
      case 'Mencari Mitra':
        return Colors.blue.shade50;
      case 'Menuju Lokasi':
        return Colors.amber.shade50;
      case 'Sedang Bekerja':
        return Colors.purple.shade50;
      default:
        return Colors.grey.shade50;
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'Selesai':
        return Colors.green.shade700;
      case 'Dibatalkan':
        return Colors.red.shade700;
      case 'Mencari Mitra':
        return Colors.blue.shade700;
      case 'Menuju Lokasi':
        return Colors.amber.shade800;
      case 'Sedang Bekerja':
        return Colors.purple.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  void _showOrderDetailSheet(BuildContext context, Map<String, dynamic> order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => OrderDetailBottomSheet(
        order: order,
        onCancel: () {
          Navigator.pop(context);
          onCancelOrder(order['id']);
        },
        onChat: () {
          Navigator.pop(context);
          onNavigateToChat(order['mitra'] ?? 'Budi Santoso');
        },
      ),
    );
  }

  Widget _buildOrderList(BuildContext context, List<Map<String, dynamic>> list, bool isOngoing) {
    if (list.isEmpty) {
      return const Center(child: Text('Tidak ada pesanan.', style: TextStyle(color: Colors.grey)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final order = list[index];
        final status = order['status'] ?? '';
        
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: InkWell(
            onTap: () => _showOrderDetailSheet(context, order),
            borderRadius: BorderRadius.circular(14),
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
                          color: _getStatusBgColor(status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: _getStatusTextColor(status),
                          ),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Total: ${formatRupiah((order['total'] as num).toDouble())}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  Text('Alamat: ${order['address']}', style: const TextStyle(fontSize: 12, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (status == 'Mencari Mitra')
                        TextButton.icon(
                          onPressed: () => onCancelOrder(order['id']),
                          icon: const Icon(Icons.cancel_outlined, size: 14, color: Colors.red),
                          label: const Text('Batalkan', style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold)),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        )
                      else
                        Row(
                          children: [
                            Text(order['mitraAvatar'] ?? '👨‍🔧', style: const TextStyle(fontSize: 16)),
                            const SizedBox(width: 6),
                            Text(order['mitra'] ?? '', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      Row(
                        children: [
                          if (status != 'Mencari Mitra' && status != 'Dibatalkan') ...[
                            IconButton(
                              icon: const Icon(Icons.chat_bubble_outline, size: 16, color: Colors.teal),
                              onPressed: () => onNavigateToChat(order['mitra'] ?? 'Budi Santoso'),
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(6),
                            ),
                            const SizedBox(width: 8),
                          ],
                          TextButton(
                            onPressed: () => _showOrderDetailSheet(context, order),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Lacak Detail', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0D9488))),
                          ),
                        ],
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class OrderDetailBottomSheet extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback onCancel;
  final VoidCallback onChat;

  const OrderDetailBottomSheet({
    super.key,
    required this.order,
    required this.onCancel,
    required this.onChat,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = order['status'] ?? '';
    final isCancelled = status == 'Dibatalkan';
    final canCancel = status == 'Mencari Mitra' || status == 'Menuju Lokasi';

    int currentStep = 0;
    if (status == 'Mencari Mitra') currentStep = 1;
    if (status == 'Menuju Lokasi') currentStep = 2;
    if (status == 'Sedang Bekerja') currentStep = 3;
    if (status == 'Selesai') currentStep = 4;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order['subServiceName'] ?? '',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Order ID: ${order['id']}',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 10),
          const Text('Status Pengiriman Jasa:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 16),
          if (isCancelled) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.cancel, color: Colors.red, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pesanan Dibatalkan', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 13)),
                        SizedBox(height: 2),
                        Text('Pesanan telah dibatalkan oleh pelanggan. Dana (jika menggunakan GoTuPay) telah dikembalikan.', style: TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            _buildStep(context, 'Pesanan Diterima', 'Pesanan Anda telah masuk sistem', currentStep >= 0, currentStep == 0, false),
            _buildStep(context, 'Mencari Mitra/Teknisi', 'Mencocokkan dengan teknisi terdekat', currentStep >= 1, currentStep == 1, false),
            _buildStep(context, 'Teknisi Menuju Lokasi', 'Teknisi (${order['mitra']}) sedang dalam perjalanan', currentStep >= 2, currentStep == 2, false),
            _buildStep(context, 'Sedang Pengerjaan', 'Teknisi sedang melakukan servis', currentStep >= 3, currentStep == 3, false),
            _buildStep(context, 'Selesai', 'Pekerjaan selesai & garansi 7 hari diaktifkan', currentStep >= 4, currentStep == 4, true),
          ],
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 10),
          if (status != 'Mencari Mitra') ...[
            const Text('Teknisi Anda:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 10),
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.teal.withOpacity(0.1),
                  child: Text(order['mitraAvatar'] ?? '👨‍🔧', style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order['mitra'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 14),
                          SizedBox(width: 4),
                          Text('4.9', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          SizedBox(width: 8),
                          Text('• Jasa Terverifikasi', style: TextStyle(color: Colors.grey, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!isCancelled)
                  IconButton(
                    icon: const Icon(Icons.chat_bubble, color: Color(0xFF0D9488)),
                    onPressed: onChat,
                  ),
              ],
            ),
            const SizedBox(height: 20),
          ],
          const Text('Rincian Pembayaran:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 10),
          _buildInvoiceRow('Subtotal', formatRupiah((order['price'] as num).toDouble())),
          _buildInvoiceRow('Biaya Aplikasi', 'Rp 2.000'),
          const Divider(height: 16),
          _buildInvoiceRow('Total Pembayaran', formatRupiah((order['total'] as num).toDouble()), isBold: true, color: const Color(0xFF0D9488)),
          _buildInvoiceRow('Metode Pembayaran', order['paymentMethod'] == 'gotupay' ? 'GoTuPay' : 'Tunai', color: Colors.grey),
          const SizedBox(height: 24),
          if (canCancel)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Batalkan Jasa', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D9488),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStep(BuildContext context, String title, String desc, bool isDone, bool isCurrent, bool isLast) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone ? const Color(0xFF0D9488) : (isDark ? const Color(0xFF334155) : Colors.grey.shade300),
                border: isCurrent
                    ? Border.all(color: const Color(0xFF0D9488).withOpacity(0.3), width: 4)
                    : null,
              ),
              child: isDone && !isCurrent
                  ? const Center(child: Icon(Icons.check, size: 10, color: Colors.white))
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                color: isDone ? const Color(0xFF0D9488) : (isDark ? const Color(0xFF334155) : Colors.grey.shade300),
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                  color: isCurrent
                      ? (isDark ? Colors.white : Colors.black)
                      : (isDone ? (isDark ? Colors.grey.shade300 : Colors.grey.shade800) : Colors.grey),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: TextStyle(
                  fontSize: 10,
                  color: isCurrent ? const Color(0xFF0D9488) : Colors.grey,
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceRow(String label, String val, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(val, style: TextStyle(fontSize: 12, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color)),
        ],
      ),
    );
  }
}

class ChatTab extends StatefulWidget {
  final List<Map<String, dynamic>> orders;
  final String? activeChatMitra;
  final VoidCallback onChatClosed;

  const ChatTab({
    super.key,
    required this.orders,
    this.activeChatMitra,
    required this.onChatClosed,
  });

  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab> {
  String? _selectedMitra;
  final Map<String, List<Map<String, dynamic>>> _messagesByMitra = {};
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _messagesByMitra['Budi Santoso'] = [
      {'sender': 'mitra', 'text': 'Halo kak, saya Budi teknisi GoTu. Saya sedang menuju ke lokasi Anda.', 'time': '14:02'},
      {'sender': 'user', 'text': 'Baik pak, hati-hati di jalan ya.', 'time': '14:03'},
    ];
    _messagesByMitra['Siti Aminah'] = [
      {'sender': 'mitra', 'text': 'Halo kak, pembersihan untuk besok pagi jam 9 ya.', 'time': 'Kemarin'},
      {'sender': 'user', 'text': 'Iya betul mba.', 'time': 'Kemarin'},
    ];
  }

  @override
  void didUpdateWidget(ChatTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activeChatMitra != null && widget.activeChatMitra != _selectedMitra) {
      setState(() {
        _selectedMitra = widget.activeChatMitra;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty || _selectedMitra == null) return;

    final now = DateTime.now();
    final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    setState(() {
      _messagesByMitra.putIfAbsent(_selectedMitra!, () => []).add({
        'sender': 'user',
        'text': text,
        'time': timeStr,
      });
      _messageController.clear();
    });
    _scrollToBottom();

    _triggerAutoReply(_selectedMitra!, text);
  }

  void _triggerAutoReply(String mitraName, String userMessage) {
    Timer(const Duration(milliseconds: 1500), () {
      if (!mounted || _selectedMitra != mitraName) return;

      final now = DateTime.now();
      final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

      String replyText = "Baik kak, pesan Anda telah diterima.";
      final msgLower = userMessage.toLowerCase();
      if (msgLower.contains('di mana') || msgLower.contains('posisi') || msgLower.contains('lokasi')) {
        replyText = "Saya sudah di dekat lokasi Kak, sekitar 5 menit lagi sampai.";
      } else if (msgLower.contains('ac') || msgLower.contains('dingin') || msgLower.contains('bocor')) {
        replyText = "Siap kak, nanti saya siapkan peralatan untuk servis dan pengerjaan.";
      } else if (msgLower.contains('alamat') || msgLower.contains('rumah') || msgLower.contains('nomor')) {
        replyText = "Oke kak, patokannya sudah sesuai dengan map GPS yang tertera.";
      } else if (msgLower.contains('siap') || msgLower.contains('oke') || msgLower.contains('ok')) {
        replyText = "Siap, terima kasih banyak kak!";
      } else if (msgLower.contains('halo') || msgLower.contains('p') || msgLower.contains('pagi') || msgLower.contains('siang') || msgLower.contains('sore')) {
        replyText = "Halo kak! Ada yang bisa saya bantu terkait pengerjaan jasanya?";
      }

      setState(() {
        _messagesByMitra.putIfAbsent(mitraName, () => []).add({
          'sender': 'mitra',
          'text': replyText,
          'time': timeStr,
        });
      });
      _scrollToBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_selectedMitra != null) {
      return _buildChatRoom(isDark);
    }

    final List<Map<String, dynamic>> activeChats = [];
    activeChats.add({
      'name': 'Budi Santoso',
      'avatar': '👨‍🔧',
      'specialty': 'Servis AC & Elektronik',
      'lastMessage': _messagesByMitra['Budi Santoso']?.last['text'] ?? 'Mulai chat dengan teknisi.',
      'time': '14:03',
      'status': 'Online',
    });

    activeChats.add({
      'name': 'Siti Aminah',
      'avatar': '👩‍🔧',
      'specialty': 'Cleaning Specialist',
      'lastMessage': _messagesByMitra['Siti Aminah']?.last['text'] ?? 'Mulai chat.',
      'time': 'Kemarin',
      'status': 'Offline',
    });

    for (var order in widget.orders) {
      final mName = order['mitra'] ?? '';
      if (mName.isNotEmpty && mName != 'Budi Santoso' && mName != 'Siti Aminah') {
        final lastMsg = _messagesByMitra[mName]?.last['text'] ?? 'Menunggu konfirmasi teknisi.';
        activeChats.add({
          'name': mName,
          'avatar': order['mitraAvatar'] ?? '👨‍🔧',
          'specialty': order['serviceName'] ?? 'Mitra Jasa',
          'lastMessage': lastMsg,
          'time': 'Baru saja',
          'status': 'Online',
        });
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('Kotak Masuk', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: activeChats.isEmpty
              ? const Center(child: Text('Belum ada percakapan aktif.', style: TextStyle(color: Colors.grey)))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: activeChats.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final chat = activeChats[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      onTap: () {
                        setState(() {
                          _selectedMitra = chat['name'];
                        });
                        _scrollToBottom();
                      },
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.teal.withOpacity(0.1),
                        child: Text(chat['avatar'] ?? '👨‍🔧', style: const TextStyle(fontSize: 24)),
                      ),
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(chat['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text(chat['time'] ?? '', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              chat['lastMessage'] ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.grey.shade600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              chat['status'] ?? 'Offline',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: chat['status'] == 'Online' ? Colors.green : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildChatRoom(bool isDark) {
    final name = _selectedMitra!;
    final list = _messagesByMitra[name] ?? [];

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        setState(() {
          _selectedMitra = null;
        });
        widget.onChatClosed();
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    setState(() {
                      _selectedMitra = null;
                    });
                    widget.onChatClosed();
                  },
                ),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.teal.withOpacity(0.1),
                  child: Text(name == 'Siti Aminah' ? '👩‍🔧' : '👨‍🔧', style: const TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text('Online • Sedang Bekerja', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              color: isDark ? const Color(0xFF0F172A) : Colors.grey.shade50,
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final msg = list[index];
                  final isMe = msg['sender'] == 'user';
                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                      decoration: BoxDecoration(
                        color: isMe
                            ? const Color(0xFF0D9488)
                            : (isDark ? const Color(0xFF1E293B) : Colors.white),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
                          bottomRight: isMe ? Radius.zero : const Radius.circular(16),
                        ),
                        boxShadow: [
                          if (!isMe)
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            msg['text'] ?? '',
                            style: TextStyle(
                              color: isMe ? Colors.white : (isDark ? Colors.white : Colors.black87),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Text(
                              msg['time'] ?? '',
                              style: TextStyle(
                                color: isMe ? Colors.white70 : Colors.grey,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Tulis pesan...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      fillColor: isDark ? const Color(0xFF0F172A) : Colors.grey.shade100,
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: const Color(0xFF0D9488),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 18),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AccountTab extends StatelessWidget {
  final double walletBalance;
  final String userName;
  final String phoneNumber;
  final Function(String) onNameChanged;
  final VoidCallback onTopUp;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const AccountTab({
    super.key,
    required this.walletBalance,
    required this.userName,
    required this.phoneNumber,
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
                    Text(phoneNumber, style: const TextStyle(fontSize: 12, color: Colors.grey)),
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
