import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class DeviceSearchPage extends StatefulWidget {
  @override
  _DeviceSearchPageState createState() => _DeviceSearchPageState();
}

class _DeviceSearchPageState extends State<DeviceSearchPage>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Mock state - replace with your controller logic
  bool isSearching = true;
  bool devicesFound = false;

  @override
  void initState() {
    super.initState();
    _checkBluetooth();
    // Initialize animation controllers
    _pulseController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    // Setup animations
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));
    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
    ));
    // Start animations
    _pulseController.repeat(reverse: true);
    _fadeController.forward();
    _slideController.forward();
    // Simulate search timeout
    Future.delayed(Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          isSearching = false;
          devicesFound = false;
        });
      }
    });
  }

  Future<void> _checkBluetooth() async {
    final isOn = await FlutterBluePlus.adapterState.first == BluetoothAdapterState.on;
    if (!isOn) {
      if (mounted) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: Text('Bluetooth Required'.tr),
            content: Text('Bluetooth is not enabled. Please turn on Bluetooth to discover devices.'.tr),
            actions: [
              TextButton(
                onPressed: () async {
                  await FlutterBluePlus.turnOn();
                  Navigator.of(context).pop();
                  // After turning on, show searching for 10 seconds
                  if (mounted) {
                    setState(() {
                      isSearching = true;
                    });
                    _pulseController.repeat(reverse: true);
                    Future.delayed(Duration(seconds: 10), () {
                      if (mounted) {
                        setState(() {
                          isSearching = false;
                          devicesFound = false;
                        });
                      }
                    });
                  }
                },
                child:  Text('Turn On'.tr),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Get.back();
                },
                child:  Text('Cancel'.tr),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0F1419), // Dark background
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F1419),
              Color(0xFF1A1F2E),
              Color(0xFF0F1419),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              
              Expanded(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 800),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: Offset(0, 0.1),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: isSearching 
                    ? _buildSearchingView()
                    : _buildNoDevicesView(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget _buildSearchingView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Animated search icon
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF4F46E5).withOpacity(0.3),
                      Color(0xFF7C3AED).withOpacity(0.1),
                    ],
                  ),
                ),
                child: Icon(
                  Icons.bluetooth_searching_rounded,
                  size: 60,
                  color: Color(0xFF4F46E5),
                ),
              ),
            );
          },
        ),
        
        SizedBox(height: 32),
        
        // Pulsing dots animation
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            return AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                double delay = index * 0.3;
                double animationValue = (_pulseController.value + delay) % 1.0;
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF4F46E5).withOpacity(
                      0.3 + (0.7 * animationValue),
                    ),
                  ),
                );
              },
            );
          }),
        ),
        
        SizedBox(height: 24),
        
        Text(
          'Searching for devices...'.tr,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        
        SizedBox(height: 8),
        
        Text(
          'Make sure your device is nearby and discoverable'.tr,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
        
        SizedBox(height: 48),
        
        // Cancel button
        ElevatedButton(
          onPressed: () => Get.back(),
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF2A3441),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: Text(
            'Cancel Search'.tr,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildNoDevicesView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // No devices icon
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF2A3441),
          ),
          child: Icon(
            Icons.bluetooth_disabled_rounded,
            size: 60,
            color: Colors.white.withOpacity(0.6),
          ),
        ),
        
        SizedBox(height: 32),
        
        Text(
          'No devices found'.tr,
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        SizedBox(height: 12),
        
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 48),
          child: Text(
            'We couldn\'t find any compatible devices nearby. Make sure your device is turned on and in pairing mode.'.tr,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 16,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        
        SizedBox(height: 48),
        
        // Action buttons
        Column(
          children: [
            SizedBox(
              width: 200,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    isSearching = true;
                  });
                  _pulseController.repeat(reverse: true);
                  
                  // Simulate search again
                  Future.delayed(Duration(seconds: 5), () {
                    if (mounted) {
                      setState(() {
                        isSearching = false;
                        devicesFound = false;
                      });
                    }
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.refresh_rounded, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Search Again'.tr,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 16),
            
            SizedBox(
              width: 200,
              child: OutlinedButton(
                onPressed: () => Get.back(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Color(0xFF2A3441)),
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Go Back'.tr,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        ),
        
        SizedBox(height: 32),
        
        // Tips section
        Container(
          margin: EdgeInsets.symmetric(horizontal: 24),
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Color(0xFF2A3441).withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Color(0xFF4F46E5).withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    color: Color(0xFF4F46E5),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Tips'.tr,
                    style: TextStyle(
                      color: Color(0xFF4F46E5),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Text(
                '• Make sure Bluetooth is enabled\n'
                '• Keep devices within 10 meters\n'
                '• Check if device is in pairing mode\n'
                '• Try restarting your device'.tr,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}