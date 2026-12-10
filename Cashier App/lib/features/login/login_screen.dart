import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/services/staff_auth_service.dart';
import '../../data/services/cashier_api_service.dart';
import '../../core/network/api_exception.dart';
import '../home/home_screen.dart';
import 'login_widgets.dart';

class _StationOption {
  final String id;
  final String name;
  final List<_WindowOption> windows;

  const _StationOption({
    required this.id,
    required this.name,
    required this.windows,
  });
}

class _WindowOption {
  final String id;
  final String name;

  const _WindowOption({required this.id, required this.name});
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _codeController = TextEditingController();
  final _passController = TextEditingController();
  bool _obscurePassword = true;
  String _selectedWindow = '';
  String? _stationId;
  String? _windowId;
  List<_StationOption> _stations = [];
  bool _isLoadingLocations = true;
  String? _locationsError;
  bool _isLoading = false;
  final StaffAuthService _authService = StaffAuthService();
  final CashierApiService _cashierApi = CashierApiService();

  @override
  void initState() {
    super.initState();
    _loadStationsAndWindows();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _loadStationsAndWindows() async {
    setState(() {
      _isLoadingLocations = true;
      _locationsError = null;
    });
    try {
      final stationDtos = await _cashierApi.stations();
      final stations = stationDtos.map((value) {
        if (value is! Map) {
          throw const FormatException('Invalid station response');
        }
        final json = Map<String, dynamic>.from(value);
        final id = json['id']?.toString() ?? '';
        if (id.isEmpty) {
          throw const FormatException('Station response is missing its ID');
        }
        return (
          id: id,
          name: json['nameAr']?.toString() ??
              json['nameEn']?.toString() ??
              json['code']?.toString() ??
              id
        );
      }).toList();

      final stationWindows = await Future.wait(
        stations.map((station) async {
          final windowDtos = await _cashierApi.stationWindows(station.id);
          final windows = windowDtos.map((value) {
            if (value is! Map) {
              throw FormatException(
                'Invalid window response for ${station.name}',
              );
            }
            final json = Map<String, dynamic>.from(value);
            final id =
                json['windowId']?.toString() ?? json['id']?.toString() ?? '';
            if (id.isEmpty) {
              throw FormatException(
                'Window response for ${station.name} is missing its ID',
              );
            }
            final number =
                json['windowNumber']?.toString() ?? json['number']?.toString();
            final name = json['nameAr']?.toString() ??
                json['name']?.toString() ??
                json['windowName']?.toString() ??
                (number == null ? id : 'شباك $number');
            return _WindowOption(id: id, name: name);
          }).toList();
          return _StationOption(
            id: station.id,
            name: station.name,
            windows: windows,
          );
        }),
      );
      if (stationWindows.isEmpty) {
        throw StateError('لم يتم العثور على محطات متاحة');
      }
      if (!mounted) return;
      setState(() {
        _stations = stationWindows;
        _isLoadingLocations = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingLocations = false;
        _locationsError = error.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تحميل المحطات والشبابيك: $error')),
      );
    }
  }

  Future<void> _selectStationWindow() async {
    if (_isLoadingLocations) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('جارٍ تحميل المحطات والشبابيك')),
      );
      return;
    }
    if (_locationsError != null) {
      await _loadStationsAndWindows();
      return;
    }

    final selection = await showModalBottomSheet<
        ({String stationId, String windowId, String label})>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.7,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              for (final station in _stations)
                ExpansionTile(
                  title: Text(station.name, style: AppFonts.bodyBold),
                  subtitle: Text(station.id, style: AppFonts.subtitle),
                  initiallyExpanded: station.id == _stationId,
                  children: station.windows.isEmpty
                      ? const [
                          ListTile(title: Text('لا توجد شبابيك لهذه المحطة')),
                        ]
                      : [
                          for (final window in station.windows)
                            ListTile(
                              title: Text(window.name),
                              subtitle: Text(window.id),
                              trailing: station.id == _stationId &&
                                      window.id == _windowId
                                  ? const Icon(Icons.check,
                                      color: AppColors.primaryRed)
                                  : null,
                              onTap: () => Navigator.pop(
                                context,
                                (
                                  stationId: station.id,
                                  windowId: window.id,
                                  label: '${station.name} · ${window.name}',
                                ),
                              ),
                            ),
                        ],
                ),
            ],
          ),
        ),
      ),
    );
    if (selection == null || !mounted) return;
    setState(() {
      _stationId = selection.stationId;
      _windowId = selection.windowId;
      _selectedWindow = selection.label;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12, right: 16, left: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    color: AppColors.softBlueBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.confirmation_number_outlined,
                    color: AppColors.primaryRed,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(AppStrings.staffLoginTitle,
                    style: AppFonts.displayTitle),
                const SizedBox(height: 8),
                const Text(AppStrings.staffLoginSubtitle,
                    style: AppFonts.subtitle),
                const SizedBox(height: 28),
                LoginTextField(
                  label: AppStrings.employeeCode,
                  controller: _codeController,
                  prefixIcon: Icons.person_outline,
                  isFocusedStyle: true,
                ),
                const SizedBox(height: 16),
                LoginTextField(
                  label: AppStrings.password,
                  controller: _passController,
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  suffixWidget: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.slateGray,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                const SizedBox(height: 16),
                StationWindowSelector(
                  label: AppStrings.stationWindow,
                  selectedValue: _isLoadingLocations
                      ? 'جارٍ تحميل المحطات والشبابيك...'
                      : _selectedWindow,
                  onTap: _selectStationWindow,
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: _forgotPassword,
                    child: Text(
                      AppStrings.forgotPassword,
                      style: AppFonts.bodyMedium
                          .copyWith(color: AppColors.linkBlue),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                PrimaryActionButton(
                  label: AppStrings.loginBtn,
                  icon: Icons.lock_outline,
                  onPressed: _isLoading ? null : _login,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _forgotPassword() async {
    final reset = await showDialog<bool>(
      context: context,
      builder: (_) => ForgotPasswordDialog(authService: _authService),
    );
    if (reset == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تغيير كلمة المرور بنجاح')),
      );
    }
  }

  Future<void> _login() async {
    if (_codeController.text.trim().isEmpty || _passController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل كود الموظف وكلمة السر')),
      );
      return;
    }
    if (_stationId == null || _windowId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر المحطة والشباك أولاً')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authService.login(
        employeeCode: _codeController.text.trim(),
        password: _passController.text,
        role: 'Cashier',
        stationId: _stationId,
        windowId: _windowId,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (error) {
      if (!mounted) return;
      final message =
          error is ApiException ? error.message : 'تعذر الاتصال بالخادم';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
