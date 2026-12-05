import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:drift/drift.dart' show Value;

import 'data/database.dart';
import 'data/radio_channel.dart';
import 'widgets/repeater_settings.dart';
import 'widgets/session_history.dart';
import 'data/file_download.dart';
import 'time_display.dart';
import 'data/csv_transfer.dart';
import 'data/session_report_pdf.dart';
import 'branding.dart';
import 'grid_locator.dart';
import 'quick_contact_autofill.dart';
import 'quick_contact_parser.dart';
import 'widgets/grid_locator_field.dart';
import 'widgets/contact_workspace.dart';
import 'widgets/contact_form_layout.dart';
import 'widgets/report_capture_surface.dart';
import 'map/offline_map.dart';
import 'map/map_settings.dart';
import 'map/station_presence.dart';
import 'map/contact_color.dart';
import 'map/contact_scene.dart';
import 'map/elevation.dart';
import 'map/map_compass.dart';
import 'browser_new_contact_shortcut_stub.dart'
    if (dart.library.js_interop) 'browser_new_contact_shortcut_web.dart';
import 'app_update_service_stub.dart'
    if (dart.library.js_interop) 'app_update_service_web.dart';
import 'browser_connectivity_stub.dart'
    if (dart.library.js_interop) 'browser_connectivity_web.dart';
import 'browser_android_download_stub.dart'
    if (dart.library.js_interop) 'browser_android_download_web.dart';

final _appUpdates = createAppUpdateService();
final _browserConnectivity = createBrowserConnectivity();

bool _defaultKeyboardOptimized() =>
    kIsWeb ||
    (defaultTargetPlatform != TargetPlatform.iOS &&
        defaultTargetPlatform != TargetPlatform.android);

HomeLayout _defaultHomeLayout() =>
    defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS
    ? HomeLayout.sidebar
    : HomeLayout.bottomPanels;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MapLibreMap.useHybridComposition = true;
  const dsn = String.fromEnvironment('SENTRY_DSN');
  const release = String.fromEnvironment('SENTRY_RELEASE');
  const dist = String.fromEnvironment('SENTRY_DIST');
  const environment = String.fromEnvironment(
    'SENTRY_ENVIRONMENT',
    defaultValue: 'production',
  );
  if (dsn.trim().isEmpty) {
    runApp(const UsraR3App());
    return;
  }
  await SentryFlutter.init((options) {
    options.dsn = dsn;
    options.sendDefaultPii = false;
    options.environment = environment;
    if (release.trim().isNotEmpty) options.release = release;
    if (dist.trim().isNotEmpty) options.dist = dist;
    options.tracesSampleRate = 0.0;
    // Profiling is disabled; this option is experimental in the SDK.
    // ignore: experimental_member_use
    options.profilesSampleRate = 0.0;
    // Do not enqueue or transmit events while the browser is offline. The
    // online/offline listeners update this value without restarting the app.
    options.beforeSend = (event, hint) =>
        _browserConnectivity.isOnline ? event : null;
    options.beforeSendTransaction = (event, hint) =>
        _browserConnectivity.isOnline ? event : null;
  }, appRunner: () => runApp(const UsraR3App()));
}

enum AppTheme { system, light, dark }

enum HomeLayout { bottomPanels, sidebar }

class OperatorProfile {
  const OperatorProfile({this.callsign = '', this.name = '', this.grid = ''});
  final String callsign;
  final String name;
  final String grid;
}

String? validateCallsign(String? value, {bool required = true}) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) return required ? 'Campo obrigatório' : null;
  return RegExp(r'\d').hasMatch(normalized)
      ? null
      : 'O indicativo deve conter pelo menos um número';
}

class UsraR3App extends StatefulWidget {
  const UsraR3App({super.key});

  @override
  State<UsraR3App> createState() => _UsraR3AppState();
}

class _UsraR3AppState extends State<UsraR3App> {
  final database = UsraDatabase();
  final navigatorKey = GlobalKey<NavigatorState>();
  AppTheme theme = AppTheme.system;
  DisplayTimeZone displayTimeZone = DisplayTimeZone.brasilia;
  OperatorProfile profile = const OperatorProfile();
  bool setupDone = false;
  bool loading = true;
  bool mergePrecision = true;
  bool lastOnly = false;
  int mapMaxAgeHours = defaultContactMaxAgeHours;
  int mapWarningMinutes = defaultContactWarningMinutes;
  bool keepScreenOn = true;
  bool keyboardOptimized = _defaultKeyboardOptimized();
  bool quickInsertMode = false;
  HomeLayout homeLayout = _defaultHomeLayout();
  MapSettings mapSettings = const MapSettings();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppBranding.name,
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: dark
                ? Brightness.light
                : Brightness.dark,
            systemStatusBarContrastEnforced: false,
            systemNavigationBarContrastEnforced: false,
          ),
          child: ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: SafeArea(
              maintainBottomViewPadding: true,
              child: TimeDisplay(
                zone: displayTimeZone,
                child: AppUpdateBanner(
                  service: _appUpdates,
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        );
      },
      themeMode: switch (theme) {
        AppTheme.system => ThemeMode.system,
        AppTheme.light => ThemeMode.light,
        AppTheme.dark => ThemeMode.dark,
      },
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: loading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : setupDone
          ? HomePage(
              profile: profile,
              database: database,
              mergePrecision: mergePrecision,
              lastOnly: lastOnly,
              mapMaxAgeHours: mapMaxAgeHours,
              mapWarningMinutes: mapWarningMinutes,
              mapSettings: mapSettings,
              keyboardOptimized: keyboardOptimized,
              quickInsertMode: quickInsertMode,
              homeLayout: homeLayout,
              onMapSettingsChanged: _setMapSettings,
              onOpenSettings: _openSettings,
            )
          : SetupWizard(onComplete: _completeSetup),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFF36F21),
        brightness: brightness,
      ),
      scaffoldBackgroundColor: dark
          ? const Color(0xFF17120F)
          : const Color(0xFFFFFBF7),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF241B16) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: dark ? const Color(0xFF3A2A21) : const Color(0xFFEADFD7),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: const Color(0xFFF36F21), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    );
  }

  Future<void> _loadPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    final callsign = preferences.getString('operator.callsign') ?? '';
    final name = preferences.getString('operator.name') ?? '';
    final grid = preferences.getString('operator.grid') ?? '';
    final savedTheme = preferences.getString('theme');
    final legacyRepeaterGrid = preferences.getString('map.repeaterGrid');
    if (legacyRepeaterGrid != null) {
      await database.migrateRepeaterGrid(legacyRepeaterGrid);
      await preferences.remove('map.repeaterGrid');
    }
    if (!mounted) return;
    setState(() {
      profile = OperatorProfile(callsign: callsign, name: name, grid: grid);
      setupDone = callsign.isNotEmpty && name.isNotEmpty;
      theme = AppTheme.values.firstWhere(
        (value) => value.name == savedTheme,
        orElse: () => AppTheme.system,
      );
      mergePrecision = preferences.getBool('map.mergePrecision') ?? true;
      lastOnly = preferences.getBool('map.lastOnly') ?? false;
      mapMaxAgeHours =
          preferences.getInt('map.maxAgeHours') ?? defaultContactMaxAgeHours;
      mapWarningMinutes =
          preferences.getInt('map.warningMinutes') ??
          defaultContactWarningMinutes;
      mapSettings = MapSettings.read(preferences);
      displayTimeZone = DisplayTimeZone.read(preferences);
      keepScreenOn = preferences.getBool('keepScreenOn') ?? true;
      keyboardOptimized =
          preferences.getBool('keyboardOptimized') ??
          _defaultKeyboardOptimized();
      quickInsertMode = preferences.getBool('quickInsertMode') ?? false;
      homeLayout = HomeLayout.values.firstWhere(
        (value) => value.name == preferences.getString('homeLayout'),
        orElse: _defaultHomeLayout,
      );
      loading = false;
    });
    await _toggleKeepScreenOn(keepScreenOn);
  }

  Future<void> _toggleKeepScreenOn(bool enable) async {
    if (kIsWeb) return;
    try {
      await WakelockPlus.toggle(enable: enable);
    } catch (_) {
      // Some browsers do not expose the Screen Wake Lock API. This setting
      // is optional and must never prevent the application from starting.
    }
  }

  Future<void> _completeSetup(OperatorProfile value) async {
    await _saveProfile(value);
    if (mounted) {
      setState(() {
        profile = value;
        setupDone = true;
      });
    }
  }

  Future<void> _saveProfile(OperatorProfile value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('operator.callsign', value.callsign);
    await preferences.setString('operator.name', value.name);
    await preferences.setString('operator.grid', value.grid);
  }

  Future<void> _openSettings() async {
    final result = await navigatorKey.currentState!.push<_SettingsResult>(
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          profile: profile,
          theme: theme,
          displayTimeZone: displayTimeZone,
          mergePrecision: mergePrecision,
          lastOnly: lastOnly,
          mapMaxAgeHours: mapMaxAgeHours,
          mapWarningMinutes: mapWarningMinutes,
          keepScreenOn: keepScreenOn,
          keyboardOptimized: keyboardOptimized,
          quickInsertMode: quickInsertMode,
          homeLayout: homeLayout,
          showCompass: mapSettings.showCompass,
          focusNewRecord: mapSettings.focusNewRecord,
          database: database,
        ),
      ),
    );
    if (result != null) {
      await _saveProfile(result.profile);
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('theme', result.theme.name);
      await result.displayTimeZone.save(preferences);
      await preferences.setBool('map.mergePrecision', result.mergePrecision);
      await preferences.setBool('map.lastOnly', result.lastOnly);
      await preferences.setInt('map.maxAgeHours', result.mapMaxAgeHours);
      await preferences.setInt('map.warningMinutes', result.mapWarningMinutes);
      await preferences.setBool('keepScreenOn', result.keepScreenOn);
      await preferences.setBool('keyboardOptimized', result.keyboardOptimized);
      await preferences.setBool('quickInsertMode', result.quickInsertMode);
      await preferences.setString('homeLayout', result.homeLayout.name);
      await _setMapSettings(
        MapSettings(
          showLines: mapSettings.showLines,
          showAll: mapSettings.showAll,
          showPrecision: mapSettings.showPrecision,
          showElevation: mapSettings.showElevation,
          showCompass: result.showCompass,
          focusNewRecord: result.focusNewRecord,
          showCallsigns: mapSettings.showCallsigns,
        ),
      );
      await _toggleKeepScreenOn(result.keepScreenOn);
      if (mounted) {
        setState(() {
          profile = result.profile;
          theme = result.theme;
          displayTimeZone = result.displayTimeZone;
          mergePrecision = result.mergePrecision;
          lastOnly = result.lastOnly;
          mapMaxAgeHours = result.mapMaxAgeHours;
          mapWarningMinutes = result.mapWarningMinutes;
          keepScreenOn = result.keepScreenOn;
          keyboardOptimized = result.keyboardOptimized;
          quickInsertMode = result.quickInsertMode;
          homeLayout = result.homeLayout;
        });
      }
    }
  }

  Future<void> _setMapSettings(MapSettings value) async {
    setState(() => mapSettings = value);
    await value.save(await SharedPreferences.getInstance());
  }
}

class AppUpdateBanner extends StatefulWidget {
  const AppUpdateBanner({
    required this.service,
    required this.child,
    super.key,
  });

  final AppUpdateService service;
  final Widget child;

  @override
  State<AppUpdateBanner> createState() => _AppUpdateBannerState();
}

class _AppUpdateBannerState extends State<AppUpdateBanner> {
  StreamSubscription<void>? _subscription;
  bool _updateAvailable = false;

  @override
  void initState() {
    super.initState();
    _subscription = widget.service.updates.listen((_) {
      if (mounted) setState(() => _updateAvailable = true);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_updateAvailable)
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'O software foi atualizado em segundo plano.\n'
                        'Recarregue a página para usar a nova versão.',
                      ),
                    ),
                    TextButton(
                      onPressed: widget.service.activate,
                      child: const Text('Recarregar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class SetupWizard extends StatefulWidget {
  const SetupWizard({super.key, required this.onComplete});
  final ValueChanged<OperatorProfile> onComplete;

  @override
  State<SetupWizard> createState() => _SetupWizardState();
}

class _SetupWizardState extends State<SetupWizard> {
  final formKey = GlobalKey<FormState>();
  final callsign = TextEditingController();
  final name = TextEditingController();
  final grid = TextEditingController();
  bool locating = false;

  @override
  void dispose() {
    callsign.dispose();
    name.dispose();
    grid.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Brand(),
                  const SizedBox(height: 36),
                  Text(
                    'Configure seu perfil',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Essas informações identificam o operador neste dispositivo.',
                    style: TextStyle(color: Color(0xFF71717A)),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: callsign,
                    autocorrect: false,
                    enableSuggestions: false,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [UpperCaseFormatter()],
                    decoration: const InputDecoration(labelText: 'Indicativo'),
                    validator: validateCallsign,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: name,
                    autocorrect: false,
                    enableSuggestions: false,
                    textCapitalization: TextCapitalization.words,
                    inputFormatters: [CapitalizeWordsFormatter()],
                    decoration: const InputDecoration(
                      labelText: 'Nome do operador',
                    ),
                    validator: (v) =>
                        v!.trim().isEmpty ? 'Informe o nome' : null,
                  ),
                  const SizedBox(height: 14),
                  GridLocatorField(controller: grid),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: locating ? null : _useGps,
                      icon: const Icon(Icons.my_location),
                      label: Text(locating ? 'Localizando...' : 'Usar GPS'),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _finish,
                    child: const Text('Começar a operar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  void _finish() {
    if (formKey.currentState!.validate()) {
      widget.onComplete(
        OperatorProfile(
          callsign: callsign.text.trim().toUpperCase(),
          name: capitalizeWordInitials(name.text.trim()),
          grid: grid.text.trim().toUpperCase(),
        ),
      );
    }
  }

  Future<void> _useGps() async {
    setState(() => locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Ative o serviço de localização');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Permissão de localização negada');
      }
      final position = await Geolocator.getCurrentPosition();
      grid.text = GridLocator.fromCoordinates(
        position.latitude,
        position.longitude,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    }
    if (mounted) setState(() => locating = false);
  }
}

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.profile,
    required this.database,
    required this.onOpenSettings,
    required this.mergePrecision,
    required this.lastOnly,
    required this.mapMaxAgeHours,
    this.mapWarningMinutes = defaultContactWarningMinutes,
    this.keyboardOptimized = false,
    this.quickInsertMode = false,
    this.homeLayout = HomeLayout.bottomPanels,
    this.mapSettings = const MapSettings(),
    this.onMapSettingsChanged,
  });
  final OperatorProfile profile;
  final UsraDatabase database;
  final VoidCallback onOpenSettings;
  final bool mergePrecision;
  final bool lastOnly;
  final int mapMaxAgeHours;
  final int mapWarningMinutes;
  final bool keyboardOptimized;
  final bool quickInsertMode;
  final HomeLayout homeLayout;
  final MapSettings mapSettings;
  final ValueChanged<MapSettings>? onMapSettingsChanged;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  static const _repeaterFrequency = 'repeater';
  static const _simplexFrequency = 'simplex';
  final formKey = GlobalKey<FormState>();
  final _callsignFocusNode = FocusNode();
  final _viaFocusNode = FocusNode();
  final _operatorFocusNode = FocusNode();
  final _locationFocusNode = FocusNode();
  final _powerFocusNode = FocusNode();
  final _stationFocusNode = FocusNode();
  final _energyFocusNode = FocusNode();
  final _trafficFocusNode = FocusNode();
  final _trafficMessageFocusNode = FocusNode();
  final _quickContactFocusNode = FocusNode();
  final callsign = TextEditingController();
  final via = TextEditingController();
  String frequency = _repeaterFrequency;
  List<Repeater> _repeaters = const [];
  StreamSubscription<List<Repeater>>? _repeatersSubscription;
  int? _selectedRepeaterId;
  int _channelRevision = 0;

  Repeater? get _selectedRepeater =>
      _repeaters.where((r) => r.id == _selectedRepeaterId).firstOrNull ??
      _repeaters.firstOrNull;

  double get _selectedFrequencyMhz => frequency == _simplexFrequency
      ? defaultSimplexMhz
      : _selectedRepeater?.rxMhz ?? defaultRepeaterRxMhz;

  String? get _selectedRepeaterGrid => frequency == _simplexFrequency
      ? null
      : _selectedRepeater == null
      ? widget.mapSettings.repeaterGrid
      : _selectedRepeater!.grid;

  String? get _selectedRepeaterCallsign => frequency == _simplexFrequency
      ? null
      : _selectedRepeater?.callsign ?? defaultRepeaterCallsign;

  double? get _selectedRepeaterTxMhz => frequency == _simplexFrequency
      ? null
      : _selectedRepeater?.txMhz ?? defaultRepeaterTxMhz;

  bool _onSelectedFrequency(LogEntry entry) =>
      entry.frequency == frequency &&
      (contactFrequencyMhz(entry) - _selectedFrequencyMhz).abs() < 0.000001;
  final operator = TextEditingController();
  final location = TextEditingController();
  final power = TextEditingController();
  final station = TextEditingController(text: 'P - Portátil');
  final traffic = TextEditingController(text: 'S - Sem tráfego');
  final energy = TextEditingController(text: 'B - Bateria');
  final trafficMessage = TextEditingController();
  final quickContact = TextEditingController();
  QuickContactDraft _quickDraft = const QuickContactDraft();
  QuickContactCompletion? _quickCompletion;
  final _quickFormRevision = ValueNotifier<int>(0);
  Stream<List<LogEntry>>? _activeLogsStream;
  DateTime? _streamSession;
  Stream<List<LogEntry>> get _logsStream {
    if (_activeLogsStream == null || _streamSession != _networkStartedAt) {
      _streamSession = _networkStartedAt;
      _activeLogsStream = widget.database.watchActiveNetwork(_streamSession);
    }
    return _activeLogsStream!;
  }

  int _quickAutofillRevision = 0;
  final _panelScrollController = ScrollController();
  final _mapBearing = ValueNotifier<double>(0);
  final _mapElevationRange = ValueNotifier<ElevationRange?>(null);
  Future<void> Function()? _resetMapNorth;
  double? _scrollOffsetBeforeKeyboard;
  bool _keyboardWasOpen = false;
  double _lastKeyboardInset = 0;
  int _mapFocusRequest = 0;
  String _lastMapFocusGrid = '';
  final _hoveredCallsign = ValueNotifier<String>('');
  DateTime? _networkStartedAt;
  DateTime? _historicalMapSession;
  DateTime? _historicalMapEndedAt;
  StationDisconnections _disconnections = StationDisconnections();
  Timer? _presenceTimer;
  String? _prefilledPresenceKey;
  int _autofillRevision = 0;
  String? _autofilledCallsign;
  List<String>? _autofilledValues;
  bool _autofillEdited = false;
  DateTime? _exportingReportStartedAt;
  BrowserNewContactShortcut? _browserNewContactShortcut;

  @override
  void initState() {
    super.initState();
    _callsignFocusNode.addListener(_onCallsignFocusChanged);
    for (final controller in _detailControllers) {
      controller.addListener(_onContactDetailsChanged);
    }
    FocusManager.instance.addListener(_scrollToFocusedField);
    WidgetsBinding.instance.addObserver(this);
    _watchRepeaters();
    _loadFrequency();
    _loadNetworkState();
    _browserNewContactShortcut = installBrowserNewContactShortcut(_newContact);
  }

  Future<void> _loadNetworkState() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString('network.startedAt');
    final closed = preferences.getString('network.closedAt');
    final started = raw == null || closed != null
        ? null
        : DateTime.tryParse(raw)?.toUtc();
    if (mounted) {
      setState(() {
        _networkStartedAt = started;
        _disconnections = StationDisconnections.read(preferences);
      });
    }
  }

  Future<void> _openNetwork() async {
    final started = DateTime.now().toUtc();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('network.startedAt', started.toIso8601String());
    await preferences.remove('network.closedAt');
    if (mounted) {
      setState(() {
        _historicalMapSession = null;
        _historicalMapEndedAt = null;
        _networkStartedAt = started;
      });
    }
  }

  Future<void> _closeNetwork() async {
    final started = _networkStartedAt;
    if (started == null) return;
    final confirmed = await _confirmCloseNetwork();
    if (!confirmed) return;
    final ended = DateTime.now().toUtc();
    await widget.database.closeNetwork(started, ended);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('network.closedAt', ended.toIso8601String());
    if (mounted) setState(() => _networkStartedAt = null);
  }

  void _toggleHistoricalMap(DateTime startedAt, DateTime endedAt) {
    if (_networkStartedAt != null) return;
    setState(() {
      if (_historicalMapSession == startedAt) {
        _historicalMapSession = null;
        _historicalMapEndedAt = null;
      } else {
        _historicalMapSession = startedAt;
        _historicalMapEndedAt = endedAt;
      }
    });
  }

  Future<bool> _confirmCloseNetwork() async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Encerrar rede?'),
            content: const Text(
              'A rede será encerrada e não será mais possível registrar novos contatos nela.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Encerrar'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _scrollToFocusedField() {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.mounted && _keyboardIsOpen) {
        if (!_keyboardWasOpen) {
          _keyboardWasOpen = true;
          _scrollOffsetBeforeKeyboard = _panelScrollController.hasClients
              ? _panelScrollController.offset
              : null;
        }
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          alignment: 0.5,
        );
      }
    });
  }

  bool get _keyboardIsOpen => MediaQuery.viewInsetsOf(context).bottom > 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    if ((inset - _lastKeyboardInset).abs() < 0.5) return;
    _lastKeyboardInset = inset;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateKeyboardScroll();
    });
  }

  @override
  void didChangeMetrics() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateKeyboardScroll();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  void _updateKeyboardScroll() {
    final keyboardOpen = _keyboardIsOpen;
    if (keyboardOpen && !_keyboardWasOpen) {
      _keyboardWasOpen = true;
      _scrollOffsetBeforeKeyboard = _panelScrollController.hasClients
          ? _panelScrollController.offset
          : null;
    } else if (!keyboardOpen && _keyboardWasOpen) {
      _keyboardWasOpen = false;
      final offset = _scrollOffsetBeforeKeyboard;
      _scrollOffsetBeforeKeyboard = null;
      if (offset != null && _panelScrollController.hasClients) {
        _panelScrollController.animateTo(
          offset,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    }
    if (keyboardOpen) {
      _scrollToFocusedField();
      // The keyboard and the temporary list spacer can animate/layout in
      // separate frames. Retry after both have settled so the final fields
      // are not left just above the keyboard edge.
      Future<void>.delayed(const Duration(milliseconds: 350), () {
        if (mounted && _keyboardIsOpen) _scrollToFocusedField();
      });
    }
  }

  void _watchRepeaters() {
    _repeatersSubscription = widget.database.watchRepeaters().listen(
      (repeaters) {
        if (!mounted) return;
        setState(() {
          final previousMhz = _selectedFrequencyMhz;
          _repeaters = repeaters;
          if (previousMhz != _selectedFrequencyMhz) _channelRevision++;
        });
      },
      onError: (Object error, StackTrace stack) {
        FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack),
        );
      },
    );
  }

  Future<void> _loadFrequency() async {
    final preferences = await SharedPreferences.getInstance();
    if (mounted && _channelRevision == 0) {
      setState(() {
        final previousMhz = _selectedFrequencyMhz;
        frequency =
            preferences.getString('contact.frequency') == _simplexFrequency
            ? _simplexFrequency
            : _repeaterFrequency;
        _selectedRepeaterId = preferences.getInt('contact.repeaterId');
        if (previousMhz != _selectedFrequencyMhz) _channelChanged();
      });
    }
  }

  Future<void> _setFrequency(String value) async {
    if (frequency == value) return;
    setState(() {
      frequency = value;
      _channelChanged();
    });
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('contact.frequency', value);
  }

  Future<void> _selectRepeater(int id) async {
    setState(() {
      _selectedRepeaterId = id;
      _channelChanged();
    });
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt('contact.repeaterId', id);
  }

  void _channelChanged() {
    _channelRevision++;
    if (widget.quickInsertMode) {
      _onQuickContactChanged(quickContact.text);
    } else if (_autofilledValues != null &&
        power.text == _autofilledValues![3]) {
      power.clear();
    }
  }

  Widget _repeaterPicker(
    int id,
    List<DropdownMenuItem<int>> items,
    ValueChanged<int?> onChanged,
  ) => DropdownButton<int>(
    isExpanded: true,
    value: id,
    items: items,
    onChanged: onChanged,
  );

  DropdownMenuItem<int> _repeaterItem(Repeater repeater) => DropdownMenuItem(
    value: repeater.id,
    child: Text(
      '${repeater.callsign} · RX ${formatMhz(repeater.rxMhz)} MHz',
      overflow: TextOverflow.ellipsis,
    ),
  );

  void _newContact() {
    _autofillRevision++;
    _forgetAutofill();
    _prefilledPresenceKey = null;
    formKey.currentState?.reset();
    quickContact.clear();
    _quickDraft = const QuickContactDraft();
    setState(() {
      callsign.clear();
      via.clear();
      operator.clear();
      location.clear();
      power.clear();
      station.text = 'P - Portátil';
      energy.text = 'B - Bateria';
      traffic.text = 'S - Sem tráfego';
      trafficMessage.clear();
    });
    _callsignFocusNode.requestFocus();
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.database != widget.database) {
      _repeatersSubscription?.cancel();
      _watchRepeaters();
    }
  }

  @override
  void dispose() {
    _repeatersSubscription?.cancel();
    _callsignFocusNode.removeListener(_onCallsignFocusChanged);
    for (final controller in _detailControllers) {
      controller.removeListener(_onContactDetailsChanged);
    }
    FocusManager.instance.removeListener(_scrollToFocusedField);
    WidgetsBinding.instance.removeObserver(this);
    _browserNewContactShortcut?.dispose();
    _presenceTimer?.cancel();
    _panelScrollController.dispose();
    _mapBearing.dispose();
    _hoveredCallsign.dispose();
    _quickFormRevision.dispose();
    _mapElevationRange.dispose();
    _callsignFocusNode.dispose();
    _quickContactFocusNode.dispose();
    _viaFocusNode.dispose();
    for (final node in [
      _operatorFocusNode,
      _locationFocusNode,
      _powerFocusNode,
      _stationFocusNode,
      _energyFocusNode,
      _trafficFocusNode,
      _trafficMessageFocusNode,
    ]) {
      node.dispose();
    }
    for (final c in [
      callsign,
      via,
      operator,
      location,
      power,
      station,
      traffic,
      energy,
      trafficMessage,
      quickContact,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Do not autofocus a parent of the form. When the sidebar relayouts as
    // the IME opens, that parent could compete with the quick-entry field and
    // make it lose focus after the first character.
    final scaffold = _buildScaffold(context);
    if (kIsWeb) return scaffold;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, control: true):
            _newContact,
        const SingleActivator(LogicalKeyboardKey.keyN, shift: true):
            _newContact,
      },
      child: scaffold,
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final view = View.of(context);
    // SafeArea already reserves the navigation bar below this page. Only
    // subtract the part of the keyboard that overlaps the page itself.
    final keyboardOverlap = math.max(
      0.0,
      mediaQuery.viewInsets.bottom -
          view.viewPadding.bottom / view.devicePixelRatio,
    );
    return MediaQuery(
      data: mediaQuery.copyWith(
        viewInsets: mediaQuery.viewInsets.copyWith(bottom: keyboardOverlap),
      ),
      child: _buildPageScaffold(context),
    );
  }

  Widget _buildPageScaffold(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: MediaQuery.sizeOf(context).width < 700,
    body: LayoutBuilder(
      builder: (context, constraints) {
        final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
        final mobile =
            defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS;
        final showMap = kIsWeb || mobile;
        final screen = MediaQuery.sizeOf(context);
        final useBottomPanels =
            showMap &&
            widget.homeLayout == HomeLayout.bottomPanels &&
            constraints.maxWidth >= 700 &&
            (!mobile ||
                (screen.shortestSide >= 600 && screen.width > screen.height));
        final header = Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppBranding.name,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            IconButton(
              onPressed: widget.onOpenSettings,
              icon: const Icon(Icons.settings_outlined),
              tooltip: 'Configurações',
            ),
          ],
        );
        final titleStyle =
            (useBottomPanels
                    ? Theme.of(context).textTheme.titleLarge
                    : Theme.of(context).textTheme.headlineSmall)
                ?.copyWith(fontWeight: FontWeight.w700);
        final showLandscapeClock =
            constraints.maxWidth >= 700 &&
            constraints.maxWidth > constraints.maxHeight;
        final contactTitle = showLandscapeClock
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text('Novo contato', style: titleStyle)),
                  const _LandscapeDateTime(),
                ],
              )
            : Text('Novo contato', style: titleStyle);
        final frequencySwitch = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: _repeaterFrequency,
                  label: _FrequencyLabel('Repetidora', null),
                ),
                ButtonSegment(
                  value: _simplexFrequency,
                  label: _FrequencyLabel('Simplex', '146.520'),
                ),
              ],
              selected: {frequency},
              onSelectionChanged: (value) => _setFrequency(value.first),
            ),
            if (frequency == _repeaterFrequency)
              if (_selectedRepeater case final repeater?)
                _repeaterPicker(
                  repeater.id,
                  _repeaters.map(_repeaterItem).toList(),
                  (value) {
                    if (value != null) _selectRepeater(value);
                  },
                ),
          ],
        );
        final formChildren = <Widget>[
          contactTitle,
          if (!useBottomPanels) ...[
            const SizedBox(height: 6),
            Text(
              'Registre uma comunicação rapidamente.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
          ] else
            const SizedBox(height: 4),
          if (_networkStartedAt == null)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _openNetwork,
                icon: const Icon(Icons.cell_tower),
                label: const Text('Fazer abertura da rede'),
              ),
            ),
          if (!useBottomPanels) ...[
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: frequencySwitch),
            if (_networkStartedAt != null) const SizedBox(height: 12),
          ],
          if (_networkStartedAt != null)
            widget.quickInsertMode
                ? _buildQuickContactForm()
                : _buildContactForm(useBottomPanels),
        ];
        final logs = StreamBuilder<List<LogEntry>>(
          stream: _logsStream,
          builder: (context, snapshot) {
            final allEntries = snapshot.data ?? const <LogEntry>[];
            final presence = _currentPresence(allEntries);
            final markerColors = _currentContactMarkerColors(allEntries);
            _presenceTimer?.cancel();
            final next = presence.nextChange;
            if (next != null) {
              final delay = next.difference(DateTime.now().toUtc());
              _presenceTimer = Timer(
                delay.isNegative ? Duration.zero : delay,
                () {
                  if (mounted) setState(() {});
                },
              );
            }
            final entries = allEntries.where((entry) {
              if (_onSelectedFrequency(entry)) return true;
              // Keep contacts on retired channels accessible until the session closes.
              return frequency == _repeaterFrequency &&
                  entry.frequency == _repeaterFrequency &&
                  _repeaters.isNotEmpty &&
                  !_repeaters.any((r) => r.rxMhz == contactFrequencyMhz(entry));
            }).toList();
            final openNetworkIsEmpty =
                _networkStartedAt != null &&
                !entries.any(
                  (entry) => entry.networkStartedAt == _networkStartedAt,
                );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (presence.warnings.isNotEmpty) ...[
                  Builder(
                    builder: (context) {
                      final colors = Theme.of(context).colorScheme;
                      final dark = colors.brightness == Brightness.dark;
                      final warningColor = dark
                          ? Colors.orange.shade300
                          : Colors.orange.shade800;
                      return Container(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                        decoration: BoxDecoration(
                          color: dark
                              ? colors.surfaceContainerHighest
                              : Colors.orange.shade50,
                          border: Border.all(
                            color: warningColor.withValues(
                              alpha: dark ? 0.7 : 1,
                            ),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: warningColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Estações sem contato recente',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: warningColor,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                                CircleAvatar(
                                  radius: 13,
                                  backgroundColor: warningColor,
                                  child: Text(
                                    '${presence.warnings.length}',
                                    style: TextStyle(
                                      color: dark
                                          ? Colors.black87
                                          : Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ...presence.warnings.map(
                              (entry) => Card(
                                margin: const EdgeInsets.only(bottom: 6),
                                elevation: 0,
                                color: dark
                                    ? colors.surfaceContainer
                                    : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: warningColor.withValues(
                                      alpha: dark ? 0.55 : 1,
                                    ),
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.only(
                                    left: 12,
                                    right: 4,
                                  ),
                                  leading: Icon(
                                    Icons.cell_tower,
                                    color: warningColor,
                                  ),
                                  title: Text(
                                    '${entry.callsign} — ${entry.operatorName}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(_formatDate(entry.createdAt)),
                                  trailing: IconButton(
                                    tooltip:
                                        'Preencher novo contato com ${entry.callsign}',
                                    color: warningColor,
                                    icon: const Icon(Icons.refresh),
                                    onPressed: () => _prefillStation(entry),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                if (!useBottomPanels && _networkStartedAt != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 6),
                    child: Text(
                      _networkTitle(_networkStartedAt),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (openNetworkIsEmpty) ...[
                  Text(
                    'Ainda não houve nenhum contato.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                ..._buildSavedLogSessions(
                  entries,
                  allEntries,
                  markerColors,
                  showTitle: useBottomPanels,
                ),
                const SizedBox(height: 12),
                Text(
                  'Registros salvos',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                SessionHistory(
                  database: widget.database,
                  frequency: frequency,
                  activeSession: _networkStartedAt,
                  title: (start, end) => _networkTitle(start, end),
                  card: (entry, page) => _buildSavedLogCard(
                    entry,
                    page,
                    _historicalContactMarkerColors(page),
                  ),
                  export: _exportSessionReport,
                  map: _toggleHistoricalMap,
                  mapSession: _historicalMapSession,
                  exporting: _exportingReportStartedAt,
                  maxSessionHeight: null,
                ),
              ],
            );
          },
        );
        final panel = ListView(
          controller: _panelScrollController,
          padding: const EdgeInsets.all(20),
          children: [
            header,
            const SizedBox(height: 8),
            ...formChildren,
            const SizedBox(height: 28),
            logs,
            // Reserve only a minimal scroll range for the last field. This
            // spacer disappears when the keyboard closes.
            if (keyboardInset > 0) const SizedBox(height: 40),
          ],
        );
        // Keep the sidebar viewport stable while the IME opens. Reducing the
        // ListView height here rebuilds its layout on the first character and
        // can interrupt the TextField's composing connection/cursor.
        final panelForLayout = panel;
        if (!showMap) return panel;
        final map = _buildMap(controlsInMap: !useBottomPanels);
        if (useBottomPanels) {
          return ContactWorkspace(
            map: map,
            keyboardInset: keyboardInset,
            mapBottomOverlay: _buildMapBottomOverlay(),
            form: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [...formChildren, const SizedBox(height: 8)],
            ),
            logsHeader: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                header,
                const SizedBox(height: 8),
                SizedBox(width: double.infinity, child: frequencySwitch),
                const SizedBox(height: 8),
                if (_networkStartedAt != null)
                  SizedBox(
                    width: double.infinity,
                    child: _buildCloseNetworkButton(true),
                  ),
              ],
            ),
            logsTitle: Text(
              'Registros salvos',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            logsTitleInContent: true,
            logs: logs,
            formScrollController: _panelScrollController,
          );
        }
        if (constraints.maxWidth >= 700) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: map),
              SizedBox(
                width: constraints.maxWidth.clamp(0, 480),
                child: panelForLayout,
              ),
            ],
          );
        }
        final keyboardOpen = keyboardInset > 0;
        final availableHeight = constraints.maxHeight + keyboardInset;
        final panelHeight = 390.0.clamp(0.0, availableHeight * 0.65);
        return Column(
          children: [
            // Keep the map mounted and at its original size while typing so
            // dismissing the keyboard restores the same camera and zoom.
            Offstage(
              offstage: keyboardOpen,
              child: SizedBox(
                height: availableHeight - panelHeight,
                child: map,
              ),
            ),
            Expanded(child: panel),
          ],
        );
      },
    ),
  );

  List<Widget> _buildSavedLogSessions(
    List<LogEntry> entries,
    List<LogEntry> allEntries,
    Map<String, String> markerColors, {
    bool showTitle = true,
  }) {
    if (entries.isEmpty) return const [];
    return [
      if (showTitle)
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 6),
          child: Text(
            _networkTitle(_networkStartedAt),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      Column(
        key: ValueKey('active-contacts-$_networkStartedAt-$frequency'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final entry in entries)
            _buildSavedLogCard(entry, allEntries, markerColors),
        ],
      ),
    ];
  }

  Widget _buildSavedLogCard(
    LogEntry entry,
    List<LogEntry> allEntries,
    Map<String, String> markerColors,
  ) {
    final canModify = _canModifyLog(entry);
    final markerColor = markerColors[entry.callsign.trim().toUpperCase()];
    return MouseRegion(
      onEnter: (_) => _setHoveredCallsign(entry.callsign),
      onExit: (_) => _setHoveredCallsign(''),
      child: Dismissible(
        key: ValueKey('saved-log-${entry.id}'),
        direction: canModify
            ? DismissDirection.endToStart
            : DismissDirection.none,
        background: Container(
          margin: const EdgeInsets.only(bottom: 8),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.errorContainer,
            borderRadius: BorderRadius.zero,
          ),
          child: Icon(
            Icons.delete_outline,
            color: Theme.of(context).colorScheme.onErrorContainer,
          ),
        ),
        confirmDismiss: (_) async {
          if (!_canModifyLog(entry)) return false;
          final confirmed = await _confirmDeleteLog(entry);
          if (confirmed) await widget.database.deleteLog(entry.id);
          return confirmed;
        },
        child: Card(
          margin: const EdgeInsets.only(bottom: 8),
          elevation: 0,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: BorderSide(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.55),
            ),
          ),
          child: InkWell(
            onTap: canModify ? () => _editLog(entry) : null,
            borderRadius: BorderRadius.zero,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (markerColor != null)
                    Container(
                      width: 4,
                      color: contactMarkerColorValue(markerColor),
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        '${entry.callsign} · ${entry.operatorName}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                    if (entry.via.trim().isNotEmpty) ...[
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          _viaTitle(allEntries, entry.via),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.onSurfaceVariant,
                                                fontWeight: FontWeight.normal,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.schedule,
                                size: 15,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                _formatDate(entry.createdAt),
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.power, size: 16),
                                  const SizedBox(width: 4),
                                  Text(_energyLabel(entry.energy)),
                                  const SizedBox(width: 8),
                                  const Text('·'),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.bolt, size: 16),
                                  const SizedBox(width: 4),
                                  Text('${entry.powerWatts} W'),
                                  const SizedBox(width: 8),
                                  const Text('·'),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.radio, size: 16),
                                  const SizedBox(width: 4),
                                  Text(_stationLabel(entry.stationType)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              _contactMeta(entry),
                              if (entry.traffic == 'C' &&
                                  entry.trafficMessage.isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(top: 8),
                                  padding: const EdgeInsets.only(top: 8),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.outlineVariant,
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  width: double.infinity,
                                  child: Text(
                                    entry.trafficMessage,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                    ),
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
            ),
          ),
        ),
      ),
    );
  }

  Map<String, String> _historicalContactMarkerColors(List<LogEntry> entries) {
    final colors = <String, String>{};
    for (final entry in entries) {
      colors.putIfAbsent(
        entry.callsign.trim().toUpperCase(),
        () => contactMarkerColorHex(
          MarkerKind.selectedContact,
          stationType: entry.stationType,
          energy: entry.energy,
        ),
      );
    }
    return colors;
  }

  void _setHoveredCallsign(String callsign) {
    final normalized = callsign.trim().toUpperCase();
    _hoveredCallsign.value = normalized;
  }

  Map<String, String> _currentContactMarkerColors(List<LogEntry> entries) {
    final sessionStartedAt = _networkStartedAt;
    if (sessionStartedAt == null) return const {};
    final scene = buildContactScene(
      entries,
      now: DateTime.now().toUtc(),
      maxAgeHours: widget.mapMaxAgeHours,
      warningMinutes: widget.mapWarningMinutes,
      disconnections: _disconnections,
      showAll: widget.mapSettings.showAll,
      operatorGrid: widget.profile.grid,
      repeaterGrid: _selectedRepeaterGrid ?? '',
      selectedMode: frequency,
      selectedFrequencyMhz: _selectedFrequencyMhz,
      sessionStartedAt: sessionStartedAt,
      showLines: widget.mapSettings.showLines,
      mergePrecision: widget.mergePrecision,
      lastOnly: widget.lastOnly,
    );
    return scene.markerColorsByCallsign;
  }

  Widget _buildQuickContactForm() => ValueListenableBuilder<int>(
    valueListenable: _quickFormRevision,
    builder: (context, revision, child) => _quickContactForm(),
  );

  Widget _quickContactForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: SizedBox(height: 40, child: _buildQuickContactInput()),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 40,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: _quickDraft.canRegister ? _register : null,
              icon: const Icon(Icons.add),
              label: const Text('Registrar'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      _buildQuickDraftPreview(),
    ],
  );

  Widget _buildQuickContactInput() {
    final completion = _quickCompletion;
    final completionText = completion == null
        ? null
        : RegExp(r'\s$').hasMatch(quickContact.text)
        ? completion.text
        : ' ${completion.text}';
    // Keep the ghost completion on the same metrics as the editable text.
    // TextPainter does not inherit Android's system text scale automatically,
    // while TextField does. This made the suggestion drift into/away from the
    // caret on Android even though it looked correct in the browser.
    final textStyle = Theme.of(context).textTheme.bodyLarge;
    final textScaler = MediaQuery.textScalerOf(context);
    var cursorWidth = 0.0;
    if (completion != null &&
        quickContact.selection.isValid &&
        quickContact.selection.isCollapsed) {
      final cursor = quickContact.selection.baseOffset.clamp(
        0,
        quickContact.text.length,
      );
      final painter = TextPainter(
        text: TextSpan(
          text: quickContact.text.substring(0, cursor),
          style: textStyle,
        ),
        textDirection: Directionality.of(context),
        textScaler: textScaler,
      )..layout();
      cursorWidth = painter.width;
    }
    return Focus(
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.tab &&
            _quickCompletion != null) {
          _acceptQuickCompletion();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Stack(
        // The floating label intentionally paints just above the compact
        // field bounds. Hard-edge clipping cuts it in the sidebar layout.
        clipBehavior: Clip.none,
        children: [
          TextField(
            key: const Key('quick-contact-input'),
            controller: quickContact,
            focusNode: _quickContactFocusNode,
            autocorrect: false,
            enableSuggestions: false,
            style: textStyle,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [UpperCaseFormatter()],
            textInputAction: TextInputAction.done,
            onChanged: _onQuickContactChanged,
            onSubmitted: (_) => _register(),
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              labelText: 'Inserção rápida',
              hintText: 'PY3SC SAMUEL GG30CH 5W PORT BAT ST',
              prefixIcon: Icon(Icons.bolt),
            ),
          ),
          if (completion != null)
            Positioned(
              // Keep the ghost completion inside the field. It must be
              // allowed to overflow vertically for the floating label, but
              // never escape horizontally into the adjacent button.
              left: kIsWeb ? 48 : 52,
              right: 12,
              top: 0,
              bottom: 0,
              child: ClipRect(
                child: IgnorePointer(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: cursorWidth,
                      top: kIsWeb ? 8 : 7,
                    ),
                    child: Text(
                      completionText!,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      textScaler: textScaler,
                      style: textStyle?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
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

  void _onQuickContactChanged(String value) {
    final revision = ++_quickAutofillRevision;
    final draft = parseQuickContact(value);
    _quickDraft = draft;
    _quickCompletion = null;
    _quickFormRevision.value++;

    final selection = quickContact.selection;
    final hasMultipleTokens = value.trim().split(RegExp(r'\s+')).length > 1;
    final endedWithSpace = RegExp(r'\s$').hasMatch(value);
    if (draft.callsign.isEmpty ||
        !selection.isValid ||
        !selection.isCollapsed ||
        selection.baseOffset != value.length ||
        (!hasMultipleTokens && !endedWithSpace)) {
      return;
    }
    _loadQuickCompletion(value, draft, revision);
  }

  Future<void> _loadQuickCompletion(
    String value,
    QuickContactDraft draft,
    int revision,
  ) async {
    final selectedFrequency = frequency;
    final channelRevision = _channelRevision;
    final latest = await widget.database.latestLogForCallsign(draft.callsign);
    final latestOnFrequency = await widget.database.latestLogForCallsign(
      draft.callsign,
      frequency: selectedFrequency,
      frequencyMhz: _selectedFrequencyMhz,
    );
    if (!mounted ||
        revision != _quickAutofillRevision ||
        quickContact.text != value ||
        quickContact.selection.baseOffset != value.length ||
        _channelRevision != channelRevision) {
      return;
    }
    final completion = QuickContactCompletion.from(
      draft: draft,
      latest: latest == null
          ? null
          : QuickContactAutofillRecord(
              operatorName: latest.operatorName,
              location: latest.location,
              stationType: latest.stationType,
              energy: latest.energy,
            ),
      latestOnFrequency: latestOnFrequency == null
          ? null
          : QuickContactAutofillRecord(
              operatorName: latestOnFrequency.operatorName,
              location: latestOnFrequency.location,
              stationType: latestOnFrequency.stationType,
              energy: latestOnFrequency.energy,
              powerWatts: latestOnFrequency.powerWatts,
            ),
    );
    _quickCompletion = completion;
    _quickFormRevision.value++;
  }

  void _acceptQuickCompletion() {
    final completion = _quickCompletion;
    final selection = quickContact.selection;
    if (completion == null || !selection.isValid || !selection.isCollapsed) {
      return;
    }
    final start = selection.start;
    final end = selection.end;
    final text = quickContact.text;
    final needsSeparator =
        start > 0 && !RegExp(r'\s').hasMatch(text.substring(start - 1, start));
    final inserted = '${needsSeparator ? ' ' : ''}${completion.text}';
    final completed = text.replaceRange(start, end, inserted);
    quickContact.value = TextEditingValue(
      text: completed,
      selection: TextSelection.collapsed(offset: start + inserted.length),
    );
    _quickDraft = parseQuickContact(completed);
    _quickCompletion = null;
    _quickFormRevision.value++;
  }

  Widget _buildQuickDraftPreview() {
    final draft = _quickDraft;
    final watts = draft.powerWatts;
    final values = <String, String>{
      'Indicativo': draft.callsign,
      'Nome': draft.name,
      'Via': draft.hasVia ? draft.via : '',
      'Grid': draft.grid,
      'Potência': watts == null
          ? ''
          : '${watts.toStringAsFixed(watts % 1 == 0 ? 0 : 1)} W',
      'Estação': draft.hasStation ? _stationLabel(draft.station) : '',
      'Energia': draft.hasEnergy ? _energyLabel(draft.energy) : '',
      'Tráfego': !draft.hasTraffic
          ? ''
          : draft.traffic == 'C'
          ? draft.trafficMessage
          : _trafficLabel(draft.traffic),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: values.entries
                .map(
                  (entry) => RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodySmall,
                      children: [
                        TextSpan(
                          text: '${entry.key}: ',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: entry.value.isEmpty ? '—' : entry.value),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          SizedBox(
            height: 32,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _quickDraft.errors.isEmpty
                  ? null
                  : Text(
                      _quickDraft.errors.join(' '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactForm(bool fourColumns) => Form(
    key: formKey,
    child: FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: ContactFormLayout(
        fourColumns: fourColumns,
        compact: fourColumns,
        submitInLastColumn: fourColumns,
        showCloseButton: !fourColumns,
        fields: [
          _orderedContactField(
            0,
            TextFormField(
              controller: callsign,
              focusNode: _callsignFocusNode,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: _onCallsignChanged,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [UpperCaseFormatter()],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Indicativo'),
              onFieldSubmitted: (_) => _viaFocusNode.requestFocus(),
              validator: validateCallsign,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
          ),
          _orderedContactField(
            1,
            TextFormField(
              controller: via,
              focusNode: _viaFocusNode,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [UpperCaseFormatter()],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Via'),
              validator: (value) => validateCallsign(value, required: false),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              onFieldSubmitted: (_) => _operatorFocusNode.requestFocus(),
            ),
          ),
          _orderedContactField(
            2,
            TextFormField(
              controller: operator,
              focusNode: _operatorFocusNode,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.words,
              inputFormatters: [CapitalizeWordsFormatter()],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: fourColumns ? 'Nome' : 'Nome do operador',
              ),
              onFieldSubmitted: (_) => _locationFocusNode.requestFocus(),
              validator: _required,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
          ),
          _orderedContactField(
            3,
            GridLocatorField(
              controller: location,
              labelText: fourColumns ? 'Grid' : 'Localização ou grid',
              focusNode: _locationFocusNode,
              allowInvalid: true,
              onSubmitted: (_) => _powerFocusNode.requestFocus(),
            ),
          ),
          _orderedContactField(
            4,
            TextFormField(
              controller: power,
              focusNode: _powerFocusNode,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [PowerFormatter()],
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) => _stationFocusNode.requestFocus(),
              decoration: const InputDecoration(labelText: 'Potência (W)'),
              validator: _required,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
          ),
          _orderedContactField(
            5,
            _ChoiceField(
              controller: station,
              focusNode: _stationFocusNode,
              label: 'Estação',
              keyboardOptimized: widget.keyboardOptimized,
              values: const {'P': 'Portátil', 'M': 'Móvel', 'F': 'Fixa'},
              onSubmitted: (_) => _energyFocusNode.requestFocus(),
            ),
          ),
          _orderedContactField(
            6,
            _ChoiceField(
              controller: energy,
              focusNode: _energyFocusNode,
              label: 'Energia',
              keyboardOptimized: widget.keyboardOptimized,
              values: const {
                'B': 'Bateria',
                'G': 'Gerador',
                'AC': 'Rede elétrica',
              },
              onSubmitted: (_) => _trafficFocusNode.requestFocus(),
            ),
          ),
          _orderedContactField(
            7,
            _ChoiceField(
              controller: traffic,
              focusNode: _trafficFocusNode,
              textInputAction: TextInputAction.next,
              label: 'Tráfego',
              keyboardOptimized: widget.keyboardOptimized,
              values: const {'S': 'Sem tráfego', 'C': 'Com tráfego'},
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _choiceCode(traffic.text) == 'C'
                  ? _trafficMessageFocusNode.requestFocus()
                  : _register(),
            ),
          ),
        ],
        message: _choiceCode(traffic.text) == 'C'
            ? _orderedContactField(
                8,
                TextFormField(
                  controller: trafficMessage,
                  focusNode: _trafficMessageFocusNode,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [UpperCaseFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Mensagem (tráfego)',
                  ),
                  onFieldSubmitted: (_) => _register(),
                  validator: _required,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                ),
              )
            : null,
        closeButton: ExcludeFocus(child: _buildCloseNetworkButton(fourColumns)),
        submitButton: _orderedContactField(
          9,
          FilledButton.icon(
            onPressed: _register,
            icon: const Icon(Icons.add),
            label: const Text('Registrar'),
            style: fourColumns
                ? FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(40),
                    maximumSize: const Size.fromHeight(40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  )
                : null,
          ),
        ),
      ),
    ),
  );

  Widget _orderedContactField(int index, Widget child) => FocusTraversalOrder(
    order: NumericFocusOrder(index.toDouble()),
    child: child,
  );

  Widget _buildCloseNetworkButton(bool compact) => OutlinedButton.icon(
    onPressed: _closeNetwork,
    icon: const Icon(Icons.power_settings_new),
    label: Text(compact ? 'Fechar rede' : 'Fazer encerramento da rede'),
    style: OutlinedButton.styleFrom(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.surfaceContainerHighest
          : Colors.white,
      foregroundColor: Theme.of(context).colorScheme.primary,
      side: BorderSide(color: Theme.of(context).colorScheme.primary),
    ),
  );

  Widget _buildMap({bool controlsInMap = true}) {
    final historical = _historicalMapSession != null;
    final sessionStartedAt = historical
        ? _historicalMapSession
        : _networkStartedAt;
    final stream = historical
        ? widget.database.watchSessionEntries(startedAt: _historicalMapSession!)
        : _logsStream;
    return StreamBuilder<List<LogEntry>>(
      stream: stream,
      builder: (context, snapshot) {
        final entries = snapshot.data ?? const <LogEntry>[];
        final historicalChannel =
            historical && !entries.any(_onSelectedFrequency)
            ? entries
                      .where((entry) => entry.frequency == frequency)
                      .firstOrNull ??
                  entries.firstOrNull
            : null;
        return Padding(
          padding: const EdgeInsets.all(12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: OfflineContactsMap(
              entries: entries,
              entriesLoaded: snapshot.hasData,
              operatorGrid: widget.profile.grid,
              operatorCallsign: widget.profile.callsign,
              focusGrid: _lastMapFocusGrid,
              focusRequest: _mapFocusRequest,
              hoveredCallsignListenable: _hoveredCallsign,
              maxAgeHours: widget.mapMaxAgeHours,
              warningMinutes: widget.mapWarningMinutes,
              sessionStartedAt: sessionStartedAt,
              asOf: historical ? _historicalMapEndedAt : null,
              includeClosedSession: historical,
              disconnections: _disconnections,
              onDisconnect: _disconnectStation,
              mergePrecision: widget.mergePrecision,
              lastOnly: widget.lastOnly,
              selectedMode: historicalChannel?.frequency ?? frequency,
              selectedFrequencyMhz: historicalChannel == null
                  ? _selectedFrequencyMhz
                  : contactFrequencyMhz(historicalChannel),
              repeaterGrid: historical ? '' : (_selectedRepeaterGrid ?? ''),
              settings: widget.mapSettings,
              onSettingsChanged: widget.onMapSettingsChanged,
              onBearingChanged: (bearing) => _mapBearing.value = bearing,
              onElevationRangeChanged: (range) =>
                  _mapElevationRange.value = range,
              onResetNorthChanged: (reset) => _resetMapNorth = reset,
              controlsInMap: controlsInMap,
              onExportPng: _exportMapPng,
            ),
          ),
        );
      },
    );
  }

  Widget _buildMapBottomOverlay() {
    final showCompass = widget.mapSettings.showCompass;
    final showElevation = widget.mapSettings.showElevation;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: showCompass
              ? Align(
                  alignment: Alignment.bottomLeft,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: ValueListenableBuilder<double>(
                      valueListenable: _mapBearing,
                      builder: (context, bearing, child) => MapCompass(
                        bearing: bearing,
                        onTap: _resetMapNorth == null
                            ? null
                            : () => _resetMapNorth!(),
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Expanded(
          child: showElevation
              ? Align(
                  alignment: Alignment.bottomRight,
                  child: ValueListenableBuilder<ElevationRange?>(
                    valueListenable: _mapElevationRange,
                    builder: (context, range, child) =>
                        ElevationLegend(range: range),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Campo obrigatório' : null;

  StationPresence _currentPresence(List<LogEntry> entries) => stationPresence(
    entries,
    now: DateTime.now().toUtc(),
    sessionStartedAt: _networkStartedAt,
    mode: frequency,
    frequencyMhz: _selectedFrequencyMhz,
    maxAgeHours: widget.mapMaxAgeHours,
    warningMinutes: widget.mapWarningMinutes,
    disconnections: _disconnections,
  );

  Future<void> _disconnectStation(LogEntry entry) async {
    if (_networkStartedAt == null ||
        entry.networkStartedAt != _networkStartedAt) {
      return;
    }
    final updated = _disconnections.disconnect(entry, DateTime.now().toUtc());
    await updated.save(await SharedPreferences.getInstance());
    if (mounted) setState(() => _disconnections = updated);
  }

  Future<void> _exportMapPng(Uint8List bytes) async {
    try {
      if (kIsWeb) {
        await downloadFile(
          bytes: bytes,
          filename: 'usra-r3-mapa.png',
          mimeType: 'image/png',
        );
      } else {
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(
                bytes,
                mimeType: 'image/png',
                name: 'usra-r3-mapa.png',
              ),
            ],
            subject: 'Mapa USRA R3',
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha ao exportar o mapa: $error')),
        );
      }
    }
  }

  Future<void> _exportSessionReport(DateTime startedAt) async {
    if (_exportingReportStartedAt != null) return;
    setState(() => _exportingReportStartedAt = startedAt);
    try {
      final timeZone = TimeDisplay.of(context);
      final entries = await widget.database.logsForNetwork(startedAt);
      if (entries.isEmpty) {
        throw StateError('A sessão não possui contatos para exportar.');
      }
      final endedAt = entries
          .map((entry) => entry.networkEndedAt)
          .whereType<DateTime>()
          .fold<DateTime?>(null, (latest, value) {
            return latest == null || value.isAfter(latest) ? value : latest;
          });
      if (endedAt == null) {
        throw StateError('A sessão ainda não está encerrada.');
      }
      final mapImages = <String, Uint8List>{};
      final groups = <String, List<LogEntry>>{};
      for (final entry in entries) {
        final key = reportChannelKey(
          entry.frequency,
          entry.frequencyMhz,
          entry.repeaterCallsign,
          entry.repeaterTxMhz,
        );
        groups.putIfAbsent(key, () => []).add(entry);
      }
      for (final group in groups.entries) {
        if (!mounted) return;
        final image = await _captureReportMap(
          startedAt: startedAt,
          endedAt: endedAt,
          entries: group.value,
        );
        if (image != null) mapImages[group.key] = image;
      }
      final bytes = await SessionReportPdf.build(
        entries: entries,
        logoBytes: (await rootBundle.load(
          'assets/branding/report_logo.png',
        )).buffer.asUint8List(),
        control:
            '${widget.profile.callsign} - ${widget.profile.name} - Grid ${widget.profile.grid}',
        opening: timeZone.format(startedAt),
        closing: timeZone.format(endedAt),
        mapImages: mapImages,
      );
      final reportDate = startedAt.toIso8601String().split('T').first;
      final filename = 'usra-r3-relatorio-$reportDate.pdf';
      if (kIsWeb) {
        await downloadFile(
          bytes: bytes,
          filename: filename,
          mimeType: 'application/pdf',
        );
      } else {
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(
                bytes,
                mimeType: 'application/pdf',
                name: filename,
              ),
            ],
            subject: 'Relatório técnico USRA R3',
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha ao exportar relatório: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _exportingReportStartedAt = null);
    }
  }

  Future<Uint8List?> _captureReportMap({
    required DateTime startedAt,
    required DateTime endedAt,
    required List<LogEntry> entries,
  }) async {
    return showGeneralDialog<Uint8List>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      pageBuilder: (dialogContext, animation, secondaryAnimation) =>
          ReportCaptureSurface(
            child: _ReportMapCapture(
              entries: entries,
              startedAt: startedAt,
              endedAt: endedAt,
              operatorGrid: widget.profile.grid,
              operatorCallsign: widget.profile.callsign,
              settings: MapSettings(
                showLines: true,
                showCallsigns: true,
                showAll: widget.mapSettings.showAll,
                showPrecision: widget.mapSettings.showPrecision,
                showElevation: widget.mapSettings.showElevation,
                showCompass: widget.mapSettings.showCompass,
              ),
              mergePrecision: widget.mergePrecision,
              lastOnly: widget.lastOnly,
              maxAgeHours: widget.mapMaxAgeHours,
              warningMinutes: widget.mapWarningMinutes,
              disconnections: _disconnections,
              onCaptured: (bytes) async =>
                  Navigator.of(dialogContext).pop(bytes),
              onUnavailable: () async => Navigator.of(dialogContext).pop(),
            ),
          ),
    );
  }

  void _prefillStation(LogEntry entry) {
    if (_networkStartedAt == null ||
        entry.networkStartedAt != _networkStartedAt ||
        !_onSelectedFrequency(entry)) {
      return;
    }
    setState(() {
      if (widget.quickInsertMode) {
        quickContact.text = [
          entry.callsign,
          entry.operatorName,
          entry.location,
          '${entry.powerWatts}W',
          entry.stationType,
          entry.energy,
          if (entry.traffic == 'C') 'X',
          if (entry.traffic == 'C') entry.trafficMessage,
          if (entry.traffic == 'S') 'ST',
          if (entry.via.isNotEmpty) 'VIA',
          if (entry.via.isNotEmpty) entry.via,
        ].join(' ');
        _quickDraft = parseQuickContact(quickContact.text);
      }
      _autofillRevision++;
      _forgetAutofill();
      _prefilledPresenceKey = stationPresenceKey(entry);
      callsign.text = entry.callsign;
      via.text = entry.via;
      operator.text = entry.operatorName;
      location.text = entry.location;
      power.text = entry.powerWatts.toString();
      station.text = entry.stationType;
      energy.text = entry.energy;
      traffic.text = entry.traffic;
      trafficMessage.text = entry.trafficMessage;
      _rememberAutofill();
    });
    (widget.quickInsertMode ? _quickContactFocusNode : _callsignFocusNode)
        .requestFocus();
  }

  Future<void> _register() async {
    if (widget.quickInsertMode) {
      final draft = _quickDraft;
      if (!draft.canRegister) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                draft.errors.isNotEmpty
                    ? draft.errors.join(' ')
                    : 'Informe indicativo, nome, potência, estação, energia e tráfego.',
              ),
            ),
          );
          _quickContactFocusNode.requestFocus();
        }
        return;
      }
      if (_rejectInvalidGrid(widget.profile.grid, 'grid do operador')) return;
      await widget.database.saveLog(
        callsign: draft.callsign,
        via: draft.via,
        frequency: frequency,
        frequencyMhz: _selectedFrequencyMhz,
        repeaterGrid: _selectedRepeaterGrid,
        repeaterCallsign: _selectedRepeaterCallsign,
        repeaterTxMhz: _selectedRepeaterTxMhz,
        energy: draft.energy,
        operatorName: capitalizeWordInitials(draft.name),
        location: draft.grid,
        operatorGrid: widget.profile.grid,
        powerWatts: draft.powerWatts ?? 0,
        stationType: draft.station,
        traffic: draft.traffic,
        trafficMessage: draft.trafficMessage,
        networkStartedAt: _networkStartedAt,
      );
      if (mounted) {
        setState(() {
          if (widget.mapSettings.focusNewRecord) {
            _lastMapFocusGrid = draft.grid;
            _mapFocusRequest++;
          }
          quickContact.clear();
          _quickDraft = const QuickContactDraft();
        });
        _quickContactFocusNode.requestFocus();
      }
      return;
    }
    if (!formKey.currentState!.validate()) return;
    final savedLocation = location.text.trim();
    if (_rejectInvalidGrid(savedLocation, 'localização')) return;
    if (_rejectInvalidGrid(widget.profile.grid, 'grid do operador')) return;
    await widget.database.saveLog(
      callsign: callsign.text.trim().toUpperCase(),
      via: via.text.trim().toUpperCase(),
      frequency: frequency,
      frequencyMhz: _selectedFrequencyMhz,
      repeaterGrid: _selectedRepeaterGrid,
      repeaterCallsign: _selectedRepeaterCallsign,
      repeaterTxMhz: _selectedRepeaterTxMhz,
      energy: _choiceCode(energy.text),
      operatorName: capitalizeWordInitials(operator.text.trim()),
      location: savedLocation,
      operatorGrid: widget.profile.grid,
      powerWatts: double.parse(power.text.replaceAll(',', '.')),
      stationType: _choiceCode(station.text),
      traffic: _choiceCode(traffic.text),
      trafficMessage: trafficMessage.text.trim(),
      networkStartedAt: _networkStartedAt,
    );
    if (mounted) {
      setState(() {
        if (widget.mapSettings.focusNewRecord) {
          _lastMapFocusGrid = savedLocation;
          _mapFocusRequest++;
        }
        callsign.clear();
        _forgetAutofill();
        _prefilledPresenceKey = null;
        via.clear();
        operator.clear();
        location.clear();
        power.clear();
        station.text = 'P - Portátil';
        traffic.text = 'S - Sem tráfego';
        trafficMessage.clear();
      });
      _callsignFocusNode.requestFocus();
    }
  }

  bool _rejectInvalidGrid(String value, String label) {
    if (!GridLocator.looksLikeGrid(value) ||
        GridLocator.inspect(value).isValid) {
      return false;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Informe um $label Maidenhead válido.')),
    );
    return true;
  }

  void _onCallsignFocusChanged() {
    if (!_callsignFocusNode.hasFocus) {
      _fillFromPreviousContact();
    }
  }

  List<TextEditingController> get _detailControllers => [
    via,
    operator,
    location,
    power,
    station,
    energy,
    traffic,
    trafficMessage,
  ];

  List<String> get _detailValues => [
    via.text.trim().toUpperCase(),
    operator.text,
    GridLocator.inspect(location.text).isValid
        ? GridLocator.inspect(location.text).normalized
        : location.text,
    power.text,
    _choiceCode(station.text),
    _choiceCode(energy.text),
    _choiceCode(traffic.text),
    trafficMessage.text,
  ];

  void _rememberAutofill() {
    _autofilledCallsign = callsign.text.trim().toUpperCase();
    _autofilledValues = _detailValues;
    _autofillEdited = false;
  }

  void _forgetAutofill() {
    _autofilledCallsign = null;
    _autofilledValues = null;
    _autofillEdited = false;
    _prefilledPresenceKey = null;
  }

  void _onContactDetailsChanged() {
    if (_autofilledValues != null &&
        !listEquals(_autofilledValues, _detailValues)) {
      _autofillEdited = true;
    }
  }

  void _onCallsignChanged(String value) {
    _autofillRevision++;
    if (_autofilledCallsign == null ||
        value.trim().toUpperCase() == _autofilledCallsign) {
      return;
    }
    final clear = !_autofillEdited;
    _forgetAutofill();
    if (!clear) return;
    setState(() {
      via.clear();
      operator.clear();
      location.clear();
      power.clear();
      station.text = 'P - Portátil';
      energy.text = 'B - Bateria';
      traffic.text = 'S - Sem tráfego';
      trafficMessage.clear();
    });
  }

  Future<void> _fillFromPreviousContact() async {
    final value = callsign.text.trim().toUpperCase();
    if (value.isEmpty) return;
    if (_prefilledPresenceKey != null) {
      final key = jsonDecode(_prefilledPresenceKey!) as List<dynamic>;
      if (key[0] == _networkStartedAt?.toUtc().toIso8601String() &&
          key[1] == frequency &&
          key[2] == _selectedFrequencyMhz.toStringAsFixed(6) &&
          key[3] == value) {
        return;
      }
      _prefilledPresenceKey = null;
    }
    final selectedFrequency = frequency;
    final channelRevision = _channelRevision;
    final revision = _autofillRevision;
    final latest = await widget.database.latestLogForCallsign(value);
    final latestOnFrequency = await widget.database.latestLogForCallsign(
      value,
      frequency: selectedFrequency,
      frequencyMhz: _selectedFrequencyMhz,
    );
    if (!mounted ||
        revision != _autofillRevision ||
        callsign.text.trim().toUpperCase() != value ||
        _channelRevision != channelRevision ||
        latest == null) {
      return;
    }
    _forgetAutofill();
    operator.text = capitalizeWordInitials(latest.operatorName);
    location.text = latest.location;
    power.text = latestOnFrequency?.powerWatts.toString() ?? '';
    station.text = latest.stationType;
    energy.text = latest.energy;
    _rememberAutofill();
  }

  String _formatDate(DateTime value) =>
      TimeDisplay.of(context).format(value, compact: true);

  String _networkTitle(DateTime? startedAt, [DateTime? endedAt]) =>
      TimeDisplay.of(context).formatNetworkTitle(startedAt, endedAt);

  String _operatorNameFor(List<LogEntry> entries, String callsign) {
    final match = entries
        .where(
          (e) =>
              e.callsign.trim().toUpperCase() == callsign.trim().toUpperCase(),
        )
        .toList();
    return match.isEmpty ? '' : match.first.operatorName;
  }

  String _viaTitle(List<LogEntry> entries, String callsign) {
    final normalized = callsign.trim().toUpperCase();
    final name = _operatorNameFor(entries, normalized).trim();
    return name.isEmpty ? 'via $normalized' : 'via $normalized · $name';
  }

  String _stationLabel(String code) => switch (code.trim().toUpperCase()) {
    'P' => 'Portátil',
    'M' => 'Móvel',
    'F' => 'Fixa',
    _ => code,
  };

  String _trafficLabel(String code) => switch (code.trim().toUpperCase()) {
    'S' => 'Sem tráfego',
    'C' => 'Com tráfego',
    _ => code,
  };

  String _energyLabel(String code) => switch (code.trim().toUpperCase()) {
    'B' => 'Bateria',
    'G' => 'Gerador',
    'AC' => 'Rede elétrica',
    _ => code,
  };

  String _distanceLabel(LogEntry entry) {
    final contact = GridLocator.bounds(entry.location);
    final operatorLocation = GridLocator.bounds(entry.operatorGrid);
    if (contact == null || operatorLocation == null) {
      return '';
    }
    const earthRadiusMeters = 6371000.0;
    final lat1 = contact.centerLatitude * math.pi / 180;
    final lat2 = operatorLocation.centerLatitude * math.pi / 180;
    final deltaLat = lat2 - lat1;
    final deltaLon =
        (operatorLocation.centerLongitude - contact.centerLongitude) *
        math.pi /
        180;
    final a =
        math.pow(math.sin(deltaLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(deltaLon / 2), 2);
    final distance =
        earthRadiusMeters * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    if (distance < 1000) return '${distance.round()}m';
    final kilometers = distance / 1000;
    final value = kilometers == kilometers.roundToDouble()
        ? kilometers.toStringAsFixed(0)
        : kilometers.toStringAsFixed(1);
    return '${value}km';
  }

  Widget _contactMeta(LogEntry entry) {
    final distance = _distanceLabel(entry);
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    final location = GridLocator.inspect(entry.location);
    final displayLocation = location.isValid
        ? location.normalized
        : entry.location;
    final items = <Widget>[];
    if (distance.isNotEmpty) {
      items.addAll([
        Icon(Icons.straighten, size: 15, color: color),
        const SizedBox(width: 3),
        Text(distance),
        const SizedBox(width: 8),
        Text('·', style: TextStyle(color: color)),
        const SizedBox(width: 8),
      ]);
    }
    items.addAll([
      Icon(Icons.public, size: 15, color: color),
      const SizedBox(width: 3),
      Flexible(child: Text(displayLocation, overflow: TextOverflow.ellipsis)),
      const SizedBox(width: 8),
      Text('·', style: TextStyle(color: color)),
      const SizedBox(width: 8),
    ]);
    items.addAll([
      Icon(Icons.graphic_eq, size: 15, color: color),
      const SizedBox(width: 3),
      Flexible(
        child: Text(
          '${_entryChannelName(entry)} · ${formatMhz(contactFrequencyMhz(entry))} MHz',
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ]);
    return Row(mainAxisSize: MainAxisSize.min, children: items);
  }

  String _entryChannelName(LogEntry entry) =>
      entry.frequency == _simplexFrequency
      ? 'Simplex'
      : channelRepeaterCallsign(
              entry.frequency,
              entry.frequencyMhz,
              entry.repeaterCallsign,
            ) ??
            'Repetidora';

  Future<bool> _confirmDeleteLog(LogEntry entry) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Remover contato?'),
            content: Text(
              'O registro de ${entry.callsign} será removido permanentemente.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Remover'),
              ),
            ],
          ),
        ) ??
        false;
  }

  bool _canModifyLog(LogEntry entry) {
    final started = _networkStartedAt;
    return started != null &&
        entry.networkStartedAt == started &&
        entry.networkEndedAt == null;
  }

  Future<void> _editLog(LogEntry entry) async {
    if (!_canModifyLog(entry)) return;
    final callsign = TextEditingController(text: entry.callsign);
    final via = TextEditingController(text: entry.via);
    final operator = TextEditingController(
      text: capitalizeWordInitials(entry.operatorName),
    );
    final location = TextEditingController(text: entry.location);
    final power = TextEditingController(text: entry.powerWatts.toString());
    final station = TextEditingController(
      text: '${entry.stationType} - ${_stationLabel(entry.stationType)}',
    );
    final traffic = TextEditingController(
      text: '${entry.traffic} - ${_trafficLabel(entry.traffic)}',
    );
    final energy = TextEditingController(
      text: '${entry.energy} - ${_energyLabel(entry.energy)}',
    );
    final trafficMessage = TextEditingController(text: entry.trafficMessage);
    final key = GlobalKey<FormState>();
    var editFrequency = entry.frequency;
    final editRepeaters = _repeaters.toList();
    const originalChannel = -1;
    var editRepeaterId = entry.frequency == _repeaterFrequency
        ? originalChannel
        : (_selectedRepeater?.id ?? originalChannel);
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Editar contato'),
            content: SingleChildScrollView(
              child: Form(
                key: key,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: _repeaterFrequency,
                          label: _FrequencyLabel('Repetidora', null),
                        ),
                        ButtonSegment(
                          value: _simplexFrequency,
                          label: _FrequencyLabel('Simplex', '146.520'),
                        ),
                      ],
                      selected: {editFrequency},
                      onSelectionChanged: (value) =>
                          setDialogState(() => editFrequency = value.first),
                    ),
                    if (editFrequency == _repeaterFrequency)
                      _repeaterPicker(editRepeaterId, [
                        if (entry.frequency == _repeaterFrequency ||
                            editRepeaters.isEmpty)
                          DropdownMenuItem(
                            value: originalChannel,
                            child: Text(
                              entry.frequency == _repeaterFrequency
                                  ? '${_entryChannelName(entry)} · RX ${formatMhz(contactFrequencyMhz(entry))} MHz (registro)'
                                  : '$defaultRepeaterCallsign · RX ${formatMhz(defaultRepeaterRxMhz)} MHz',
                            ),
                          ),
                        ...editRepeaters.map(_repeaterItem),
                      ], (value) => setDialogState(() => editRepeaterId = value!)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: callsign,
                            autocorrect: false,
                            enableSuggestions: false,
                            textCapitalization: TextCapitalization.characters,
                            inputFormatters: [UpperCaseFormatter()],
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Indicativo',
                            ),
                            validator: validateCallsign,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: via,
                            autocorrect: false,
                            enableSuggestions: false,
                            textCapitalization: TextCapitalization.characters,
                            inputFormatters: [UpperCaseFormatter()],
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(labelText: 'Via'),
                            validator: (value) =>
                                validateCallsign(value, required: false),
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: operator,
                      autocorrect: false,
                      enableSuggestions: false,
                      textCapitalization: TextCapitalization.words,
                      inputFormatters: [CapitalizeWordsFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'Nome do operador',
                      ),
                      validator: _required,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                    ),
                    const SizedBox(height: 10),
                    GridLocatorField(controller: location, allowInvalid: true),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: power,
                            autocorrect: false,
                            enableSuggestions: false,
                            inputFormatters: [PowerFormatter()],
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Potência (W)',
                            ),
                            validator: validateCallsign,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ChoiceField(
                            controller: station,
                            label: 'Estação',
                            values: const {
                              'P': 'Portátil',
                              'M': 'Móvel',
                              'F': 'Fixa',
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _ChoiceField(
                            controller: energy,
                            label: 'Energia',
                            values: const {
                              'B': 'Bateria',
                              'G': 'Gerador',
                              'AC': 'Rede elétrica',
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ChoiceField(
                            controller: traffic,
                            label: 'Tráfego',
                            values: const {
                              'S': 'Sem tráfego',
                              'C': 'Com tráfego',
                            },
                            onChanged: (_) => setDialogState(() {}),
                          ),
                        ),
                      ],
                    ),
                    if (_choiceCode(traffic.text) == 'C') ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: trafficMessage,
                        autocorrect: false,
                        enableSuggestions: false,
                        inputFormatters: [UpperCaseFormatter()],
                        decoration: const InputDecoration(
                          labelText: 'Mensagem (tráfego)',
                        ),
                        validator: _required,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () async {
                  if (!_canModifyLog(entry)) {
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                    return;
                  }
                  if (!key.currentState!.validate()) return;
                  if (_rejectInvalidGrid(location.text.trim(), 'localização')) {
                    return;
                  }
                  if (_rejectInvalidGrid(
                    widget.profile.grid,
                    'grid do operador',
                  )) {
                    return;
                  }
                  final keepChannel =
                      editFrequency == entry.frequency &&
                      (editFrequency == _simplexFrequency ||
                          editRepeaterId == originalChannel);
                  final editRepeater = editFrequency == _repeaterFrequency
                      ? editRepeaters
                            .where((r) => r.id == editRepeaterId)
                            .firstOrNull
                      : null;
                  await widget.database.updateLog(
                    id: entry.id,
                    frequency: editFrequency,
                    frequencyMhz: keepChannel
                        ? null
                        : channelFrequencyMhz(
                            editFrequency,
                            editRepeater?.rxMhz,
                          ),
                    repeaterGrid: keepChannel
                        ? null
                        : (editRepeater?.grid ?? ''),
                    repeaterCallsign: keepChannel
                        ? const Value.absent()
                        : Value(editRepeater?.callsign),
                    repeaterTxMhz: keepChannel
                        ? const Value.absent()
                        : Value(editRepeater?.txMhz),
                    callsign: callsign.text.trim().toUpperCase(),
                    via: via.text.trim().toUpperCase(),
                    operatorName: capitalizeWordInitials(operator.text.trim()),
                    location: location.text.trim(),
                    powerWatts: double.parse(power.text.replaceAll(',', '.')),
                    stationType: _choiceCode(station.text),
                    traffic: _choiceCode(traffic.text),
                    energy: _choiceCode(energy.text),
                    trafficMessage: trafficMessage.text.trim(),
                  );
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                },
                child: const Text('Salvar'),
              ),
            ],
          ),
        ),
      );
    } finally {
      for (final controller in [
        callsign,
        via,
        operator,
        location,
        power,
        station,
        traffic,
        energy,
        trafficMessage,
      ]) {
        controller.dispose();
      }
    }
  }
}

String _choiceCode(String value) =>
    value.split(' - ').first.trim().toUpperCase();

class _ReportMapCapture extends StatelessWidget {
  const _ReportMapCapture({
    required this.entries,
    required this.startedAt,
    required this.endedAt,
    required this.operatorGrid,
    required this.operatorCallsign,
    required this.settings,
    required this.mergePrecision,
    required this.lastOnly,
    required this.maxAgeHours,
    required this.warningMinutes,
    required this.disconnections,
    required this.onCaptured,
    required this.onUnavailable,
  });

  final List<LogEntry> entries;
  final DateTime startedAt;
  final DateTime endedAt;
  final String operatorGrid;
  final String operatorCallsign;
  final MapSettings settings;
  final bool mergePrecision;
  final bool lastOnly;
  final int maxAgeHours;
  final int warningMinutes;
  final StationDisconnections disconnections;
  final Future<void> Function(Uint8List bytes) onCaptured;
  final Future<void> Function() onUnavailable;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      OfflineContactsMap(
        entries: entries,
        entriesLoaded: true,
        operatorGrid: operatorGrid,
        operatorCallsign: operatorCallsign,
        mergePrecision: mergePrecision,
        lastOnly: lastOnly,
        maxAgeHours: maxAgeHours,
        warningMinutes: warningMinutes,
        sessionStartedAt: startedAt,
        asOf: endedAt,
        includeClosedSession: true,
        disconnections: disconnections,
        selectedMode: entries.first.frequency,
        selectedFrequencyMhz: contactFrequencyMhz(entries.first),
        repeaterGrid: '',
        settings: settings,
        onInitialSnapshot: onCaptured,
        onInitialSnapshotUnavailable: onUnavailable,
        // Leave room around the outermost markers in the report image.
        fitPadding: 64,
      ),
    ],
  );
}

class _LandscapeDateTime extends StatefulWidget {
  const _LandscapeDateTime();

  @override
  State<_LandscapeDateTime> createState() => _LandscapeDateTimeState();
}

class _LandscapeDateTimeState extends State<_LandscapeDateTime> {
  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    key: const Key('home-date-time'),
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(
        TimeDisplay.of(context).formatClock(_now),
        key: const Key('home-clock'),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      Text(
        TimeDisplay.of(context).formatLongDate(_now),
        key: const Key('home-date'),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}

class _FrequencyLabel extends StatelessWidget {
  const _FrequencyLabel(this.name, this.frequency);

  final String name;
  final String? frequency;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          softWrap: false,
        ),
      ),
      if (frequency != null) ...[
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '$frequency MHz',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 10.5),
          ),
        ),
      ],
    ],
  );
}

class _ChoiceField extends StatefulWidget {
  const _ChoiceField({
    required this.controller,
    this.focusNode,
    required this.label,
    required this.values,
    this.onSubmitted,
    this.onChanged,
    this.textInputAction,
    this.keyboardOptimized = false,
  });
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final Map<String, String> values;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final bool keyboardOptimized;

  @override
  State<_ChoiceField> createState() => _ChoiceFieldState();
}

class _ChoiceFieldState extends State<_ChoiceField> {
  late FocusNode _focusNode;
  final _menuKey = GlobalKey<PopupMenuButtonState<String>>();
  bool _menuOpen = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant _ChoiceField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      _focusNode.removeListener(_onFocusChanged);
      if (oldWidget.focusNode == null) _focusNode.dispose();
      _focusNode = widget.focusNode ?? FocusNode();
      _focusNode.addListener(_onFocusChanged);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus) {
      _closeMenu();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focusNode.hasFocus) {
        _menuKey.currentState?.showButtonMenu();
      }
    });
  }

  void _closeMenu() {
    if (!_menuOpen || !mounted) return;
    _menuOpen = false;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: widget.controller,
        builder: (context, value, _) => TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          autocorrect: false,
          enableSuggestions: false,
          readOnly: !widget.keyboardOptimized,
          showCursor: widget.keyboardOptimized,
          onFieldSubmitted: (value) {
            final code = _choiceCode(value);
            if (widget.values.containsKey(code)) {
              widget.onSubmitted?.call(value);
            } else {
              if (widget.focusNode != null) {
                FocusScope.of(context).requestFocus(widget.focusNode);
              }
            }
          },
          onChanged: widget.onChanged,
          textInputAction: widget.textInputAction ?? TextInputAction.next,
          onEditingComplete: () {
            final code = _choiceCode(widget.controller.text);
            if (!widget.values.containsKey(code)) {
              if (widget.focusNode != null) {
                FocusScope.of(context).requestFocus(widget.focusNode);
              }
              return;
            }
            widget.controller.text = '$code - ${widget.values[code]}';
            FocusScope.of(context).nextFocus();
          },
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [
            UpperCaseFormatter(),
            LengthLimitingTextInputFormatter(2),
          ],
          decoration: InputDecoration(
            labelText: widget.label,
            suffixIcon: ExcludeFocus(
              child: PopupMenuButton<String>(
                key: _menuKey,
                requestFocus: false,
                onOpened: () => _menuOpen = true,
                onCanceled: () => _menuOpen = false,
                onSelected: (value) {
                  _menuOpen = false;
                  widget.controller.text = '$value - ${widget.values[value]}';
                  widget.onChanged?.call(value);
                },
                itemBuilder: (_) => widget.values.entries
                    .map(
                      (e) => PopupMenuItem(
                        value: e.key,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: e.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(text: ' - ${e.value}'),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) =>
              widget.values.containsKey(_choiceCode(value ?? ''))
              ? null
              : 'Use ${widget.values.keys.join(', ')}',
        ),
      );
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.profile,
    required this.theme,
    this.displayTimeZone = DisplayTimeZone.brasilia,
    required this.mergePrecision,
    required this.lastOnly,
    required this.mapMaxAgeHours,
    this.mapWarningMinutes = defaultContactWarningMinutes,
    required this.keepScreenOn,
    this.keyboardOptimized = false,
    this.quickInsertMode = false,
    this.homeLayout = HomeLayout.bottomPanels,
    required this.showCompass,
    this.focusNewRecord = false,
    required this.database,
  });
  final OperatorProfile profile;
  final AppTheme theme;
  final DisplayTimeZone displayTimeZone;
  final bool mergePrecision;
  final bool lastOnly;
  final int mapMaxAgeHours;
  final int mapWarningMinutes;
  final bool keepScreenOn;
  final bool keyboardOptimized;
  final bool quickInsertMode;
  final HomeLayout homeLayout;
  final bool showCompass;
  final bool focusNewRecord;
  final UsraDatabase database;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final Future<PackageInfo> packageInfo = PackageInfo.fromPlatform();
  late final callsign = TextEditingController(text: widget.profile.callsign);
  late final name = TextEditingController(text: widget.profile.name);
  late final grid = TextEditingController(text: widget.profile.grid);
  late AppTheme theme = widget.theme;
  late DisplayTimeZone displayTimeZone = widget.displayTimeZone;
  bool locating = false;
  bool _checkingWebUpdate = false;
  bool _clearingWebCache = false;
  late bool mergePrecision = widget.mergePrecision;
  late bool lastOnly = widget.lastOnly;
  late bool keepScreenOn = widget.keepScreenOn;
  late bool keyboardOptimized = widget.keyboardOptimized;
  late bool quickInsertMode = widget.quickInsertMode;
  late HomeLayout homeLayout = widget.homeLayout;
  late bool showCompass = widget.showCompass;
  late bool focusNewRecord = widget.focusNewRecord;
  late final maxAgeHours = TextEditingController(
    text: widget.mapMaxAgeHours.toString(),
  );
  late final warningMinutes = TextEditingController(
    text: widget.mapWarningMinutes.toString(),
  );
  @override
  void dispose() {
    callsign.dispose();
    name.dispose();
    grid.dispose();
    maxAgeHours.dispose();
    warningMinutes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Configurações')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Aparência',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        SegmentedButton<AppTheme>(
          segments: const [
            ButtonSegment(value: AppTheme.system, label: Text('Sistema')),
            ButtonSegment(value: AppTheme.light, label: Text('Claro')),
            ButtonSegment(value: AppTheme.dark, label: Text('Escuro')),
          ],
          selected: {theme},
          onSelectionChanged: (value) => setState(() => theme = value.first),
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<DisplayTimeZone>(
          initialValue: displayTimeZone,
          decoration: const InputDecoration(
            labelText: 'Fuso horário de exibição',
          ),
          items: DisplayTimeZone.values
              .map(
                (zone) =>
                    DropdownMenuItem(value: zone, child: Text(zone.label)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) setState(() => displayTimeZone = value);
          },
        ),
        const SizedBox(height: 28),
        DropdownButtonFormField<HomeLayout>(
          initialValue: homeLayout,
          decoration: const InputDecoration(
            labelText: 'Layout da tela principal',
          ),
          items: const [
            DropdownMenuItem(
              value: HomeLayout.bottomPanels,
              child: Text('Painéis inferiores'),
            ),
            DropdownMenuItem(
              value: HomeLayout.sidebar,
              child: Text('Barra lateral'),
            ),
          ],
          onChanged: (value) {
            if (value != null) setState(() => homeLayout = value);
          },
        ),
        const SizedBox(height: 20),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Agrupar grids de precisões diferentes'),
          subtitle: const Text(
            'Usa o grid mais preciso para a mesma área e indicativo.',
          ),
          value: mergePrecision,
          onChanged: (value) => setState(() => mergePrecision = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Mostrar somente o último contato por pessoa'),
          subtitle: const Text(
            'Exibe apenas um marcador para cada indicativo.',
          ),
          value: lastOnly,
          onChanged: (value) => setState(() => lastOnly = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Manter a tela ativa'),
          subtitle: const Text(
            'Impede que a tela desligue enquanto o aplicativo estiver aberto.',
          ),
          value: keepScreenOn,
          onChanged: (value) => setState(() => keepScreenOn = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Modo otimizado para teclado'),
          subtitle: const Text(
            'Permite abrir o teclado ao tocar nos campos de seleção.',
          ),
          value: keyboardOptimized,
          onChanged: (value) => setState(() => keyboardOptimized = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Modo de inserção rápida'),
          subtitle: const Text(
            'Substitui o formulário por uma única linha interpretada automaticamente.',
          ),
          value: quickInsertMode,
          onChanged: (value) => setState(() => quickInsertMode = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Mostrar bússola no mapa'),
          subtitle: const Text(
            'Exibe a bússola e o azimute no canto inferior esquerdo do mapa.',
          ),
          value: showCompass,
          onChanged: (value) => setState(() => showCompass = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Focar automaticamente no novo registro'),
          subtitle: const Text(
            'Move o mapa para a localização sempre que um registro for salvo.',
          ),
          value: focusNewRecord,
          onChanged: (value) => setState(() => focusNewRecord = value),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: maxAgeHours,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Expiração sem contato (horas)',
            helperText:
                'Somente contatos da sessão atual aparecem no mapa. O histórico permanece salvo.',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: warningMinutes,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Antecedência do aviso (minutos)',
            helperText:
                'Use 0 para desativar. Deve ser menor que o tempo de expiração.',
          ),
        ),
        const SizedBox(height: 12),
        ListTile(
          leading: const Icon(Icons.settings_input_antenna),
          title: const Text('Repetidoras'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => RepeaterSettings(database: widget.database),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Dados do operador',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: callsign,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [UpperCaseFormatter()],
          decoration: const InputDecoration(labelText: 'Indicativo'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: name,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.words,
          inputFormatters: [CapitalizeWordsFormatter()],
          decoration: const InputDecoration(labelText: 'Nome'),
        ),
        const SizedBox(height: 12),
        GridLocatorField(controller: grid),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: locating ? null : _useGps,
            icon: const Icon(Icons.my_location),
            label: Text(locating ? 'Localizando...' : 'Usar GPS'),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Dados do logbook',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _exportCsv,
          icon: const Icon(Icons.file_upload_outlined),
          label: const Text('Exportar registros para CSV'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _importing ? null : _importCsv,
          icon: const Icon(Icons.file_download_outlined),
          label: Text(
            _importing ? 'Importando...' : 'Importar registros de CSV',
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(onPressed: _save, child: const Text('Salvar alterações')),
        if (kIsWeb) ...[
          const SizedBox(height: 24),
          Text(
            'Versão web',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          FutureBuilder<PackageInfo>(
            future: packageInfo,
            builder: (context, snapshot) {
              final info = snapshot.data;
              final canDownload =
                  info != null &&
                  RegExp(r'^\d+\.\d+\.\d+$').hasMatch(info.version);
              return OutlinedButton.icon(
                onPressed: canDownload ? () => openAndroidApk(info) : null,
                icon: const Icon(Icons.android),
                label: const Text('Baixar versão Android (APK)'),
              );
            },
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _checkingWebUpdate ? null : _checkWebUpdate,
            icon: const Icon(Icons.system_update_outlined),
            label: Text(
              _checkingWebUpdate ? 'Verificando...' : 'Verificar atualizações',
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _clearingWebCache ? null : _clearWebCache,
            icon: const Icon(Icons.delete_sweep_outlined),
            label: Text(
              _clearingWebCache ? 'Limpando cache...' : 'Limpar cache web',
            ),
          ),
        ],
        const SizedBox(height: 28),
        const Divider(),
        const SizedBox(height: 16),
        Text(
          'Sobre',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        FutureBuilder<PackageInfo>(
          future: packageInfo,
          builder: (context, snapshot) {
            final info = snapshot.data;
            final version = info == null
                ? 'Carregando versão...'
                : 'Versão ${info.version} (${info.buildNumber})';
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline),
              title: Text(version),
              subtitle: const Text(AppBranding.aboutSummary),
            );
          },
        ),
        const SizedBox(height: 8),
        const Text(AppBranding.aboutCredit),
        const SizedBox(height: 6),
        const SelectableText('Site da USRA: ${AppBranding.website}'),
      ],
    ),
  );
  bool _importing = false;

  Future<void> _checkWebUpdate() async {
    setState(() => _checkingWebUpdate = true);
    try {
      await _appUpdates.checkForUpdate();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Verificação de atualização concluída.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _checkingWebUpdate = false);
    }
  }

  Future<void> _clearWebCache() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar cache web?'),
        content: const Text(
          'A aplicação será recarregada e os arquivos serão baixados novamente. '
          'Se estiver offline, ela poderá não abrir até o cache ser recriado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _clearingWebCache = true);
    await _appUpdates.clearCache();
  }

  Future<void> _exportCsv() async {
    try {
      final csv = logsToCsv(await widget.database.allLogs());
      final bytes = Uint8List.fromList(utf8.encode(csv));
      if (kIsWeb) {
        await downloadFile(
          bytes: bytes,
          filename: 'usra-r3-logbook.csv',
          mimeType: 'text/csv',
        );
      } else {
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(
                bytes,
                mimeType: 'text/csv',
                name: 'usra-r3-logbook.csv',
              ),
            ],
            subject: AppBranding.csvSubject,
          ),
        );
      }
    } catch (error) {
      if (mounted) _showTransferError(error);
    }
  }

  Future<void> _importCsv() async {
    setState(() => _importing = true);
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );
      final bytes = files.isEmpty ? null : await files.single.readAsBytes();
      if (bytes == null) return;
      final entries = csvToLogCompanions(utf8.decode(bytes));
      if (entries.isEmpty) {
        throw const FormatException('O arquivo não possui registros.');
      }
      await widget.database.importLogs(entries);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${entries.length} registro(s) importado(s).'),
          ),
        );
      }
    } catch (error) {
      if (mounted) _showTransferError(error);
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  void _showTransferError(Object error) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Falha na transferência: $error')));
  }

  void _save() {
    final hours = int.tryParse(maxAgeHours.text.trim());
    final minutes = int.tryParse(warningMinutes.text.trim());
    if (hours == null ||
        hours < 1 ||
        minutes == null ||
        minutes < 0 ||
        minutes >= hours * 60) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Informe uma expiração de pelo menos 1 hora e uma antecedência entre 0 e o total de minutos da expiração (exclusivo).',
          ),
        ),
      );
      return;
    }
    final callsignError = validateCallsign(callsign.text);
    if (callsignError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(callsignError)));
      return;
    }
    Navigator.pop(
      context,
      _SettingsResult(
        OperatorProfile(
          callsign: callsign.text.trim().toUpperCase(),
          name: capitalizeWordInitials(name.text.trim()),
          grid: grid.text.trim().toUpperCase(),
        ),
        theme,
        mergePrecision,
        lastOnly,
        math.max(
          1,
          int.tryParse(maxAgeHours.text.trim()) ?? widget.mapMaxAgeHours,
        ),
        keepScreenOn,
        keyboardOptimized,
        quickInsertMode,
        homeLayout,
        showCompass,
        focusNewRecord,
        displayTimeZone,
        minutes,
      ),
    );
  }

  Future<void> _useGps() async {
    setState(() => locating = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Permissão de localização negada');
      }
      final p = await Geolocator.getCurrentPosition();
      grid.text = GridLocator.fromCoordinates(p.latitude, p.longitude);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
    if (mounted) setState(() => locating = false);
  }
}

class _SettingsResult {
  const _SettingsResult(
    this.profile,
    this.theme,
    this.mergePrecision,
    this.lastOnly,
    this.mapMaxAgeHours,
    this.keepScreenOn,
    this.keyboardOptimized,
    this.quickInsertMode,
    this.homeLayout,
    this.showCompass,
    this.focusNewRecord,
    this.displayTimeZone,
    this.mapWarningMinutes,
  );
  final OperatorProfile profile;
  final AppTheme theme;
  final bool mergePrecision;
  final bool lastOnly;
  final int mapMaxAgeHours;
  final bool keepScreenOn;
  final bool keyboardOptimized;
  final bool quickInsertMode;
  final HomeLayout homeLayout;
  final bool showCompass;
  final bool focusNewRecord;
  final DisplayTimeZone displayTimeZone;
  final int mapWarningMinutes;
}

class _Brand extends StatelessWidget {
  const _Brand();
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColorFiltered(
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          child: Image.asset(AppBranding.markAsset, width: 28, height: 28),
        ),
        const SizedBox(width: 10),
        const Text(
          AppBranding.name,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(
    text: newValue.text.toUpperCase(),
    selection: newValue.selection,
  );
}

const _lowercaseNameConnectors = <String>{
  'a',
  'ante',
  'ao',
  'aos',
  'após',
  'as',
  'até',
  'com',
  'contra',
  'da',
  'das',
  'de',
  'do',
  'dos',
  'dum',
  'duma',
  'dumas',
  'duns',
  'e',
  'em',
  'entre',
  'mas',
  'na',
  'nas',
  'nem',
  'no',
  'nos',
  'o',
  'os',
  'para',
  'pelo',
  'pelos',
  'pela',
  'pelas',
  'perante',
  'por',
  'que',
  'se',
  'sem',
  'sob',
  'sobre',
  'trás',
  'um',
  'uma',
  'umas',
  'uns',
  'ou',
  'num',
  'numa',
  'numas',
  'nuns',
  'à',
  'às',
};

String capitalizeWordInitials(String value) {
  final wordPattern = RegExp(r'\S+');
  return value.replaceAllMapped(wordPattern, (match) {
    final word = match.group(0)!;
    final lowercaseWord = word.toLowerCase();
    if (_lowercaseNameConnectors.contains(lowercaseWord)) {
      return lowercaseWord;
    }
    return _capitalizeFirstLetter(word);
  });
}

String _capitalizeFirstLetter(String value) {
  var offset = 0;
  for (final rune in value.runes) {
    final character = String.fromCharCode(rune);
    final length = character.length;
    final isLetter = character.toUpperCase() != character.toLowerCase();
    if (isLetter) {
      return '${value.substring(0, offset)}${character.toUpperCase()}${value.substring(offset + length)}';
    }
    offset += length;
  }
  return value;
}

class CapitalizeWordsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: capitalizeWordInitials(newValue.text));
}

class PowerFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(
    text: newValue.text.replaceAll(',', '.'),
    selection: newValue.selection,
  );
}
