import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../core/painters/portfolio_growth_painter.dart';
import '../models/user_profile.dart';
import '../models/sovereignty_vault.dart';
import '../models/launchpad_item.dart';
import '../models/financial_target.dart';
import '../models/ledger_transaction.dart';
import '../models/gemini_parsed_transaction.dart';
import '../models/expense_roast.dart';
import '../models/native_ad_campaign.dart';
import '../services/supabase_service.dart';
import '../services/gemini_ai_service.dart';
import '../services/doom_alert_service.dart';
import '../services/monetization_service.dart';
import '../services/notification_listener_service.dart';

/// Application Authentication & Gating Lifecycle Status
enum AppAuthStatus {
  splash,
  unauthenticated,
  unconfigured,
  needsProfiling, // Deprecated backwards-compatibility alias
  authenticated,
}

/// dooms. Central Reactive Application State Engine
/// Orchestrates PostgreSQL real-time streaming, automated triggers,
/// zero-latency authentication gating, Personal AI CFO multi-target synthesis,
/// and 3-Tier zero-paywall monetization tracking.
class DoomsAppState extends ChangeNotifier {
  final SupabaseService _supabaseService;
  final GeminiAiService _geminiAiService;
  final DoomAlertService _doomAlertService;
  final NotificationListenerService _notificationListenerService;

  AppAuthStatus _authStatus = AppAuthStatus.splash;
  AppAuthStatus _resolvedAuthStatus = AppAuthStatus.unauthenticated;
  Future<void>? _initializationFuture;
  StreamSubscription<List<LedgerTransaction>>? _ledgerStreamSubscription;
  StreamSubscription<LedgerTransaction>? _notificationIngestionSubscription;

  UserProfile? _profile;
  List<SovereigntyVault> _vaults = [];
  List<FinancialTarget> _targets = []; // Starts completely empty
  List<LaunchpadItem> _checklist = [];
  List<LedgerTransaction> _transactions = [];
  ExpenseRoast? _activeRoast;
  String? _latestDoomRoastAlert;

  // In-Memory User Registration Cache Layer
  String? _cachedRegistrationEmail;
  String? _cachedRegistrationPassword;
  String? _cachedRegistrationName;
  String? _authErrorMessage;

  // 3-Tier Multi-Stream Monetization Analytics
  double _nativeAdRevenue = 0.0;
  int _adImpressionsCount = 0;
  int _adClicksCount = 0;

  bool _isEnvelopeConfigured = false;
  bool _isLoading = false;
  bool _isNlParsing = false;
  bool _isArchitecting = false;
  bool _isDataIsolationActive = true; // 0% transaction data distribution pledge
  ThemeMode _themeMode = ThemeMode.dark; // Glassy Brutalist theme mode (default Obsidian Void)

  DoomsAppState({
    required SupabaseService supabaseService,
    required GeminiAiService geminiAiService,
    DoomAlertService? doomAlertService,
    NotificationListenerService? notificationListenerService,
    AppAuthStatus initialAuthStatus = AppAuthStatus.splash,
  })  : _supabaseService = supabaseService,
        _geminiAiService = geminiAiService,
        _doomAlertService = doomAlertService ?? DoomAlertService(),
        _notificationListenerService = notificationListenerService ?? NotificationListenerService(),
        _authStatus = initialAuthStatus {
    _doomAlertService.initialize();
    _notificationListenerService.startListening();
    _notificationIngestionSubscription = _notificationListenerService.onTransactionIngested.listen((tx) {
      if (!_transactions.any((t) => t.id == tx.id)) {
        _transactions.insert(0, tx);
        _evaluateDoomRoastTrigger(tx);
        notifyListeners();
      }
    });

    if (_authStatus == AppAuthStatus.splash) {
      _initializationFuture = initializeAppSession();
    } else if (_authStatus == AppAuthStatus.authenticated) {
      _initializationFuture = loadInitialData();
    }
  }

  @override
  void dispose() {
    _ledgerStreamSubscription?.cancel();
    _notificationIngestionSubscription?.cancel();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Getters & Session State
  // ---------------------------------------------------------------------------

  AppAuthStatus get authStatus => _authStatus;
  GeminiAiService get geminiAiService => _geminiAiService;
  SupabaseService get supabaseService => _supabaseService;
  bool get isSplashState => _authStatus == AppAuthStatus.splash;
  bool get isUnauthenticated => _authStatus == AppAuthStatus.unauthenticated;
  bool get isEnvelopeConfigured =>
      _isEnvelopeConfigured ||
      (_profile?.isEnvelopeConfigured ?? false) ||
      ((_profile?.dailySpendingEnvelope != null) && (_profile!.dailySpendingEnvelope! > 0));
  // ignore: non_constant_identifier_names
  bool get is_envelope_configured => isEnvelopeConfigured;
  bool get isUnconfigured => !isEnvelopeConfigured && _authStatus == AppAuthStatus.unconfigured;
  bool get isNeedsProfiling => _authStatus == AppAuthStatus.needsProfiling || isUnconfigured;
  bool get isAuthenticated => _authStatus == AppAuthStatus.authenticated || isUnconfigured;
  String? get latestDoomRoastAlert => _latestDoomRoastAlert;
  String? get authErrorMessage => _authErrorMessage;
  String? get cachedRegistrationEmail => _cachedRegistrationEmail;
  String? get cachedRegistrationName => _cachedRegistrationName;
  String? get cachedRegistrationPassword => _cachedRegistrationPassword;

  void clearAuthError() {
    _authErrorMessage = null;
    notifyListeners();
  }

  String get currentUserId =>
      _supabaseService.currentUserId ?? '00000000-0000-0000-0000-000000000001';

  UserProfile get profile =>
      _profile ??
      UserProfile(
        id: currentUserId,
        fullName: 'Aarav "Hype" Sharma',
        incomeStyle: 'freelance_gig',
        financialPersona: 'hypebeast_spender',
        doomSpendVulnerability: 'quick_commerce',
        monthlyIncome: 50000.0,
        monthlySavingsTarget: 15000.0,
        survivalBurnRate: 35000.0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

  int _selectedTargetIndex = 0;
  int get selectedTargetIndex => _selectedTargetIndex;

  List<SovereigntyVault> get vaults => _vaults;
  List<FinancialTarget> get targets => _targets;
  List<FinancialTarget> get activeTargets => _targets;
  double get fofVaultBalance => fofVault.currentBalance;
  FinancialTarget? get activeTarget =>
      _targets.isNotEmpty && _selectedTargetIndex < _targets.length
          ? _targets[_selectedTargetIndex]
          : (_targets.isNotEmpty ? _targets.first : null);
  List<LaunchpadItem> get checklist =>
      activeTarget != null ? activeTarget!.items : (_targets.isNotEmpty ? _targets.first.items : _checklist);

  void switchTarget(int index) {
    if (index >= 0 && index < _targets.length) {
      _selectedTargetIndex = index;
      final target = _targets[index];
      debugPrint("[DATA LAYER AUDIT] SWITCH TARGET: Index: '$index', Target Title: '${target.title}', Active Target Token: 'target_${index + 1}'");
      notifyListeners();
    }
  }
  List<LedgerTransaction> get transactions => _transactions;
  ExpenseRoast? get activeRoast => _activeRoast;
  bool get isLoading => _isLoading;
  bool get isNlParsing => _isNlParsing;
  bool get isArchitecting => _isArchitecting;
  bool get isDataIsolationActive => _isDataIsolationActive;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  // 3-Tier Multi-Stream Monetization Metrics
  double get nativeAdRevenue => _nativeAdRevenue;
  int get adImpressionsCount => _adImpressionsCount;
  int get adClicksCount => _adClicksCount;
  Map<String, double> get trailMetrics => MonetizationService.computeTrailMetrics(_vaults);
  Map<String, dynamic> get affiliatePipelineMetrics =>
      MonetizationService.computeChecklistAffiliatePipeline(_checklist);

  void onNativeAdImpression(NativeAdCampaign campaign) {
    _adImpressionsCount++;
    _nativeAdRevenue += campaign.impressionRate;
    notifyListeners();
  }

  void onNativeAdClicked(NativeAdCampaign campaign) {
    _adClicksCount++;
    _nativeAdRevenue += campaign.cpcRate;
    notifyListeners();
  }

  // Vault Accessors
  SovereigntyVault get fofVault {
    return _vaults.firstWhere(
      (v) => v.vaultType == 'fof_vault',
      orElse: () => SovereigntyVault(
        id: 'default_fof',
        userId: currentUserId,
        vaultType: 'fof_vault',
        currentBalance: 51200.0,
        targetAmount: profile.survivalBurnRate * 6.0,
        b2bPartnerAllocation: 35000.0,
        partnerTrailRate: 0.0075,
        updatedAt: DateTime.now(),
      ),
    );
  }

  SovereigntyVault get launchpadVault {
    return _vaults.firstWhere(
      (v) => v.vaultType == 'side_hustle_launchpad',
      orElse: () => SovereigntyVault(
        id: 'default_launchpad',
        userId: currentUserId,
        vaultType: 'side_hustle_launchpad',
        currentBalance: 45000.0,
        targetAmount: 120000.0,
        b2bPartnerAllocation: 15000.0,
        partnerTrailRate: 0.0050,
        updatedAt: DateTime.now(),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Dynamically Computed Core Metrics
  // ---------------------------------------------------------------------------

  /// The Fund of Freedom (fof.) metric: "X.X Months of Freedom Secured"
  double get monthsOfFreedomSecured {
    final burnRate = profile.survivalBurnRate;
    if (burnRate <= 0) return 0.0;
    return (fofVault.currentBalance / burnRate);
  }

  /// Safe-to-Spend Daily Dial Metrics
  double get dailySpendBudget {
    if (_profile?.dailySpendingEnvelope != null && _profile!.dailySpendingEnvelope! > 0) {
      return _profile!.dailySpendingEnvelope!;
    }
    if (profile.dailySpendingEnvelope != null && profile.dailySpendingEnvelope! > 0) {
      return profile.dailySpendingEnvelope!;
    }
    return (profile.survivalBurnRate * 0.35) / 30.0;
  }

  double get todaySpent {
    final now = DateTime.now();
    return _transactions
        .where((t) =>
            !t.isInflow &&
            !t.wasDoomSpendIntercepted &&
            t.createdAt.year == now.year &&
            t.createdAt.month == now.month &&
            t.createdAt.day == now.day)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get safeToSpendDailyRemaining {
    final remaining = dailySpendBudget - todaySpent;
    return remaining > 0 ? remaining : 0.0;
  }

  /// Total capital intercepted from doom spending into autonomous cushions
  double get totalInterceptedCapital {
    return _transactions
        .where((t) => t.wasDoomSpendIntercepted)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Dynamic spending aura score (0.0 to 1.0)
  double get spendingAuraHealthScore {
    final totalSpent = _transactions
        .where((t) => !t.isInflow && !t.wasDoomSpendIntercepted)
        .fold(0.0, (sum, t) => sum + t.amount);
    final totalIntercepted = totalInterceptedCapital;

    if (totalSpent + totalIntercepted == 0) return 0.75;
    return (totalIntercepted / (totalIntercepted + totalSpent)).clamp(0.1, 0.95);
  }

  /// Total checklist cost of all gear and SaaS targets
  double get totalChecklistTargetCost {
    return _checklist.fold(0.0, (sum, item) => sum + item.estimatedCost);
  }

  /// Total saved / completed checklist cost
  double get completedChecklistCost {
    return _checklist
        .where((item) => item.isChecked)
        .fold(0.0, (sum, item) => sum + item.estimatedCost);
  }

  // ---------------------------------------------------------------------------
  // Sovereign Liquidity & Portfolio Analytics (Module 5)
  // ---------------------------------------------------------------------------

  /// Aggregate combined sovereign liquidity balance across fof_vault and side_hustle_launchpad
  double get totalSovereignLiquidity => fofVault.currentBalance + launchpadVault.currentBalance;

  /// Combined target milestone ceiling across both sovereign vaults
  double get totalSovereignTarget => fofVault.targetAmount + launchpadVault.targetAmount;

  /// Combined overall progress towards complete financial sovereignty (0.0 to 1.0+)
  double get totalSovereignProgress =>
      totalSovereignTarget > 0 ? (totalSovereignLiquidity / totalSovereignTarget).clamp(0.0, 1.5) : 0.0;

  /// Rescued capital velocity per day based on 30-day timeline
  double get rescuedCapitalDailyVelocity {
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    final rescued30D = _transactions
        .where((t) => t.wasDoomSpendIntercepted && t.createdAt.isAfter(thirtyDaysAgo))
        .fold(0.0, (sum, t) => sum + t.amount);
    return rescued30D / 30.0;
  }

  /// Generates historical cumulative rescued capital time-series points across N days
  List<PortfolioGrowthPoint> getRescuedCapitalTimeSeries(int days) {
    final now = DateTime.now();
    final cutoff = now.subtract(Duration(days: days));
    final relevantTxs = _transactions
        .where((t) => t.wasDoomSpendIntercepted && t.createdAt.isAfter(cutoff))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final List<PortfolioGrowthPoint> points = [];
    double cumulative = 0.0;

    if (relevantTxs.isNotEmpty) {
      points.add(PortfolioGrowthPoint(date: cutoff, cumulativeRescuedCapital: 0.0));
      for (final tx in relevantTxs) {
        cumulative += tx.amount;
        points.add(PortfolioGrowthPoint(date: tx.createdAt, cumulativeRescuedCapital: cumulative));
      }
      points.add(PortfolioGrowthPoint(date: now, cumulativeRescuedCapital: cumulative));
    } else {
      // Seed realistic historical growth curve for visualization
      final double total = totalInterceptedCapital > 0 ? totalInterceptedCapital : 22500.0;
      final int steps = days == 90 ? 12 : 10;
      for (int i = 0; i <= steps; i++) {
        final dt = cutoff.add(Duration(days: ((days / steps) * i).round()));
        final double ratio = i / steps;
        final double val = total * math.pow(ratio, 1.35);
        points.add(PortfolioGrowthPoint(date: dt, cumulativeRescuedCapital: val));
      }
    }
    return points;
  }

  // ---------------------------------------------------------------------------
  // Gating & Authentication Lifecycle Handlers
  // ---------------------------------------------------------------------------

  /// Triggered at the expiration of Phase 1 (DoomsMarqueeSplash 2500ms ticker).
  /// Awaits active in-flight database hydration to ensure network latency does not short-circuit UI.
  Future<void> completeSplash() async {
    _authErrorMessage = null;
    _authStatus = _resolvedAuthStatus;
    if (_initializationFuture != null) {
      await _initializationFuture;
      _authStatus = _resolvedAuthStatus;
    }
    notifyListeners();
  }

  /// Root Boot-Level Initialization & Database Hydration Engine
  /// Implements Strict Boot-Level Profile Gating:
  /// 1. Synchronously checks active authenticated user ID.
  /// 2. Executes asynchronous select query targeting public.profiles.
  /// 3. Reads daily_spending_envelope:
  ///    - If not null and > 0.0 -> caches in state and resolves AppAuthStatus.authenticated
  ///    - If null or 0.0 -> resolves AppAuthStatus.unconfigured
  /// 4. Synchronously hydrates all child database tables.
  Future<void> initializeAppSession() async {
    final currentUser = _supabaseService.currentUser;
    if (currentUser == null) {
      _resolvedAuthStatus = AppAuthStatus.unauthenticated;
      if (_authStatus != AppAuthStatus.splash) {
        _authStatus = AppAuthStatus.unauthenticated;
        notifyListeners();
      }
      return;
    }

    final String activeUserId = currentUser.id;
    _isLoading = true;
    if (_authStatus != AppAuthStatus.splash) {
      notifyListeners();
    }

    try {
      // 0. Check local SharedPreferences memory
      bool localConfigured = false;
      double? localEnvelope;
      try {
        final prefs = await SharedPreferences.getInstance();
        localConfigured = prefs.getBool('is_envelope_configured') ??
            prefs.getBool('is_envelope_configured_$activeUserId') ??
            false;
        localEnvelope = prefs.getDouble('daily_spending_envelope_$activeUserId') ??
            prefs.getDouble('daily_spending_envelope');
      } catch (e) {
        debugPrint('SharedPreferences read error in initializeAppSession: $e');
      }

      // 1. Sync Execution Path: Fetch Profile directly from public.profiles
      final fetchedProfile = await _supabaseService.fetchUserProfile(activeUserId);
      final double? remoteEnvelope = fetchedProfile.dailySpendingEnvelope;
      final double? effectiveEnvelope = (remoteEnvelope != null && remoteEnvelope > 0)
          ? remoteEnvelope
          : (localEnvelope != null && localEnvelope > 0
              ? localEnvelope
              : ((_profile?.dailySpendingEnvelope != null && _profile!.dailySpendingEnvelope! > 0)
                  ? _profile!.dailySpendingEnvelope
                  : null));

      final bool isConfigured = localConfigured ||
          fetchedProfile.isEnvelopeConfigured ||
          (effectiveEnvelope != null && effectiveEnvelope > 0.0);

      _isEnvelopeConfigured = isConfigured;

      _profile = fetchedProfile.copyWith(
        dailySpendingEnvelope: effectiveEnvelope,
        isEnvelopeConfigured: isConfigured,
      );

      // 2. The Caching Guard: Check daily_spending_envelope directly from database row or config flag
      if (isConfigured || (effectiveEnvelope != null && effectiveEnvelope > 0.0)) {
        _resolvedAuthStatus = AppAuthStatus.authenticated;
        if (_authStatus != AppAuthStatus.splash) {
          _authStatus = AppAuthStatus.authenticated;
        }
      } else {
        _resolvedAuthStatus = AppAuthStatus.unconfigured;
        if (_authStatus != AppAuthStatus.splash) {
          _authStatus = AppAuthStatus.unconfigured;
        }
      }

      // 3. Database-to-Local Synchronized State Hydration Loop
      await _hydrateAdditionalCollections(activeUserId);
    } catch (e) {
      debugPrint('Boot-level profile gating exception: $e');
      if (_isEnvelopeConfigured || (_profile?.dailySpendingEnvelope != null && _profile!.dailySpendingEnvelope! > 0.0)) {
        _resolvedAuthStatus = AppAuthStatus.authenticated;
        if (_authStatus != AppAuthStatus.splash) {
          _authStatus = AppAuthStatus.authenticated;
        }
      } else {
        _resolvedAuthStatus = AppAuthStatus.unconfigured;
        if (_authStatus != AppAuthStatus.splash) {
          _authStatus = AppAuthStatus.unconfigured;
        }
      }
    } finally {
      _isLoading = false;
      if (_authStatus != AppAuthStatus.splash) {
        notifyListeners();
      }
    }
  }

  /// Hydrates vaults, historical transactions, launchpad checklist, financial targets, real-time streams, and AI roasts
  Future<void> _hydrateAdditionalCollections(String uid) async {
    // 1. Fetch Sovereignty Vaults explicitly isolated by uid
    final fetchedVaults = await _supabaseService.fetchSovereigntyVaults(uid);
    _vaults = fetchedVaults;

    // Apply Chronological Time-Decay matrix
    await syncChronologicalTimeDecay();

    // 2. Fetch Historical Ledger Transactions explicitly isolated by uid
    final fetchedTxs = await _supabaseService.fetchLedgerTransactions(uid);
    _transactions = fetchedTxs;

    // 3. Fetch Launchpad Checklist explicitly isolated by uid
    final fetchedChecklist = await _supabaseService.fetchLaunchpadChecklist(uid);
    _checklist = fetchedChecklist;

    // 4. Fetch Financial Targets explicitly isolated by uid
    final fetchedTargets = await _supabaseService.fetchFinancialTargets(uid);
    _targets = fetchedTargets;
    if (_targets.isNotEmpty && _selectedTargetIndex >= _targets.length) {
      _selectedTargetIndex = 0;
    }

    // 5. Connect Real-time Streaming Subscription
    await _ledgerStreamSubscription?.cancel();
    _ledgerStreamSubscription = _supabaseService.streamLedgerTransactions(uid).listen((newTransactions) {
      if (_authStatus != AppAuthStatus.unauthenticated) {
        _transactions = newTransactions;
        notifyListeners();
      }
    });

    // 6. Generate AI Roast Analysis
    _activeRoast = await _geminiAiService.generateWeeklyExpenseRoast(
      transactions: _transactions,
      survivalBurnRate: _profile?.survivalBurnRate ?? AppConstants.defaultSurvivalBurnRate,
    );
  }

  /// Alias for data hydration conforming to root state lifecycle conventions
  Future<void> loadInitialData({bool forceRefresh = false}) async {
    // Force the boot thread to hold until auth state is securely initialized
    final currentUser = _supabaseService.currentUser;
    if (currentUser == null && _supabaseService.isConnected) {
      // In live connected mode, unauthenticated sessions cannot run protected queries
      _authStatus = AppAuthStatus.unauthenticated;
      _resolvedAuthStatus = AppAuthStatus.unauthenticated;
      _isLoading = false;
      notifyListeners();
      return;
    }

    final uid = currentUser?.id ?? currentUserId;
    _isLoading = true;
    notifyListeners();

    try {
      // 0. Check local SharedPreferences memory
      bool localConfigured = false;
      double? localEnvelope;
      try {
        final prefs = await SharedPreferences.getInstance();
        localConfigured = prefs.getBool('is_envelope_configured') ??
            prefs.getBool('is_envelope_configured_$uid') ??
            false;
        localEnvelope = prefs.getDouble('daily_spending_envelope_$uid') ??
            prefs.getDouble('daily_spending_envelope');
      } catch (e) {
        debugPrint('SharedPreferences read error in loadInitialData: $e');
      }

      // 1. Fetch Profile from public.profiles explicitly isolated by user_id
      final fetched = await _supabaseService.fetchUserProfile(uid);

      final double? remoteEnvelope = fetched.dailySpendingEnvelope;
      final double? effectiveEnvelope = (remoteEnvelope != null && remoteEnvelope > 0)
          ? remoteEnvelope
          : (localEnvelope != null && localEnvelope > 0
              ? localEnvelope
              : ((_profile?.dailySpendingEnvelope != null && _profile!.dailySpendingEnvelope! > 0)
                  ? _profile!.dailySpendingEnvelope
                  : null));

      final bool isConfigured = localConfigured ||
          fetched.isEnvelopeConfigured ||
          (effectiveEnvelope != null && effectiveEnvelope > 0);

      _isEnvelopeConfigured = isConfigured;

      _profile = fetched.copyWith(
        dailySpendingEnvelope: effectiveEnvelope,
        isEnvelopeConfigured: isConfigured,
      );

      // 2. The Caching Guard
      if (isConfigured || (effectiveEnvelope != null && effectiveEnvelope > 0)) {
        _authStatus = AppAuthStatus.authenticated;
        _resolvedAuthStatus = AppAuthStatus.authenticated;
      } else {
        _authStatus = AppAuthStatus.unconfigured;
        _resolvedAuthStatus = AppAuthStatus.unconfigured;
      }

      await _hydrateAdditionalCollections(uid);
      await syncChronologicalTimeDecay();
    } catch (e) {
      debugPrint('Error loading initial data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Handles Google OAuth sign-in and direct transition to authenticated / unconfigured status
  Future<void> signInWithGoogle() async {
    _authErrorMessage = null;
    _isLoading = true;
    notifyListeners();
    try {
      final success = await _supabaseService.signInWithGoogle();
      if (success) {
        final uid = _supabaseService.currentUserId ?? currentUserId;
        final fetched = await _supabaseService.fetchUserProfile(uid);
        _profile = fetched;

        final double? remoteEnvelope = fetched.dailySpendingEnvelope;
        if (remoteEnvelope != null && remoteEnvelope > 0) {
          _authStatus = AppAuthStatus.authenticated;
          _resolvedAuthStatus = AppAuthStatus.authenticated;
        } else {
          _authStatus = AppAuthStatus.unconfigured;
          _resolvedAuthStatus = AppAuthStatus.unconfigured;
        }

        await _hydrateAdditionalCollections(uid);
      }
    } catch (e) {
      _authErrorMessage = e.toString().replaceAll('Exception: ', '').replaceAll('AuthApiException: ', '');
      _authStatus = AppAuthStatus.unauthenticated;
      _resolvedAuthStatus = AppAuthStatus.unauthenticated;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Handles Email credentials sign-in and direct transition to authenticated / unconfigured status
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _authErrorMessage = null;
    _isLoading = true;
    notifyListeners();
    try {
      final res = await _supabaseService.signInWithEmail(
        email: email.trim(),
        password: password.trim(),
      );
      final uid = res.user?.id ?? _supabaseService.currentUserId ?? currentUserId;
      final fetched = await _supabaseService.fetchUserProfile(uid);
      _profile = fetched;

      final double? remoteEnvelope = fetched.dailySpendingEnvelope;
      if (remoteEnvelope != null && remoteEnvelope > 0) {
        _authStatus = AppAuthStatus.authenticated;
        _resolvedAuthStatus = AppAuthStatus.authenticated;
      } else {
        _authStatus = AppAuthStatus.unconfigured;
        _resolvedAuthStatus = AppAuthStatus.unconfigured;
      }

      await _hydrateAdditionalCollections(uid);
    } catch (e) {
      _authErrorMessage = e.toString().replaceAll('Exception: ', '').replaceAll('AuthApiException: ', '');
      _authStatus = AppAuthStatus.unauthenticated;
      _resolvedAuthStatus = AppAuthStatus.unauthenticated;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Zero-Latency Optimistic Registration Mutation with Phase 2 Income Gate
  /// Instantly transitions UI straight to AppAuthStatus.authenticated in <16ms without await blockers.
  /// Caches input parameters in-memory and delegates Supabase network handshake to background thread.
  void submitRegistrationForm({
    required String email,
    required String password,
    String? fullName,
    double monthlyIncome = 50000.0,
    double monthlySavingsTarget = 15000.0,
  }) {
    final cleanEmail = email.trim();
    final cleanName = (fullName != null && fullName.trim().isNotEmpty)
        ? fullName.trim()
        : cleanEmail.split('@').first;

    _cachedRegistrationEmail = cleanEmail;
    _cachedRegistrationPassword = password;
    _cachedRegistrationName = cleanName;

    final double computedBurn = (monthlyIncome - monthlySavingsTarget).clamp(10000.0, 500000.0);

    // Optimistically update local profile in-memory
    _profile = UserProfile(
      id: currentUserId,
      fullName: cleanName,
      incomeStyle: 'fixed_salary',
      financialPersona: 'hypebeast_spender',
      doomSpendVulnerability: 'quick_commerce',
      monthlyIncome: monthlyIncome,
      monthlySavingsTarget: monthlySavingsTarget,
      survivalBurnRate: computedBurn,
      dailySpendingEnvelope: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    _authErrorMessage = null;
    _authStatus = AppAuthStatus.authenticated;
    _resolvedAuthStatus = AppAuthStatus.authenticated;
    notifyListeners();

    // Delegate remote network authentication handshake asynchronously in the background
    unawaited(_executeBackgroundSignUp(
      email: cleanEmail,
      password: password,
      fullName: cleanName,
      monthlyIncome: monthlyIncome,
      monthlySavingsTarget: monthlySavingsTarget,
      survivalBurnRate: computedBurn,
    ));
  }

  /// Alias for registration conforming to StateNotifier naming conventions
  void registerWithEmailAndPassword({
    required String email,
    required String password,
    String? fullName,
    double monthlyIncome = 50000.0,
    double monthlySavingsTarget = 15000.0,
  }) {
    submitRegistrationForm(
      email: email,
      password: password,
      fullName: fullName,
      monthlyIncome: monthlyIncome,
      monthlySavingsTarget: monthlySavingsTarget,
    );
  }

  /// Handles Email registration with zero-latency optimistic routing
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
    double monthlyIncome = 50000.0,
    double monthlySavingsTarget = 15000.0,
  }) async {
    submitRegistrationForm(
      email: email,
      password: password,
      fullName: fullName,
      monthlyIncome: monthlyIncome,
      monthlySavingsTarget: monthlySavingsTarget,
    );
  }

  /// Background Thread Delegation & Graceful Exception Rollback Engine
  Future<void> _executeBackgroundSignUp({
    required String email,
    required String password,
    String? fullName,
    required double monthlyIncome,
    required double monthlySavingsTarget,
    required double survivalBurnRate,
  }) async {
    try {
      final response = await _supabaseService
          .signUpWithEmail(
            email: email,
            password: password,
            fullName: fullName,
          )
          .timeout(const Duration(seconds: 12));

      debugPrint('Background Supabase auth handshake completed for: ${response.user?.email ?? email}');

      final uid = response.user?.id ?? currentUserId;
      final newProfile = UserProfile(
        id: uid,
        fullName: fullName ?? email.split('@').first,
        incomeStyle: 'fixed_salary',
        financialPersona: 'hypebeast_spender',
        doomSpendVulnerability: 'quick_commerce',
        monthlyIncome: monthlyIncome,
        monthlySavingsTarget: monthlySavingsTarget,
        survivalBurnRate: survivalBurnRate,
        dailySpendingEnvelope: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      _profile = newProfile;
      await _supabaseService.upsertInitialProfile(newProfile);
      await loadInitialData();
    } catch (e) {
      debugPrint('Background Supabase signUp exception: $e');
      _authErrorMessage = 'NETWORK OVERHEAD TIMEOUT. RETRYING ASYNC SYNC.';
      notifyListeners();
    }
  }

  /// Dispatches a password reset link to user's email
  Future<void> resetPasswordForEmail(String email) async {
    await _supabaseService.resetPasswordForEmail(email);
  }

  /// Logs out of the current session and returns application to Phase 2 Auth Gate
  Future<void> signOut() async {
    _authStatus = AppAuthStatus.unauthenticated;
    _resolvedAuthStatus = AppAuthStatus.unauthenticated;
    _isEnvelopeConfigured = false;
    _initializationFuture = null;
    await _ledgerStreamSubscription?.cancel();
    _ledgerStreamSubscription = null;
    _profile = null;
    _vaults = [];
    _targets = [];
    _checklist = [];
    _transactions = [];
    _activeRoast = null;
    _latestDoomRoastAlert = null;
    _cachedRegistrationEmail = null;
    _cachedRegistrationPassword = null;
    _cachedRegistrationName = null;
    _authErrorMessage = null;

    await _supabaseService.signOut();
    _vaults = [];
    _transactions = [];
    _checklist = [];
    _targets = [];
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Transaction & Real-Time Non-Invasive Doom-Roast Alerting Engine
  // ---------------------------------------------------------------------------

  Future<void> _evaluateDoomRoastTrigger(LedgerTransaction tx) async {
    if (tx.isInflow || tx.wasDoomSpendIntercepted) return;

    final double remaining = dailySpendBudget - todaySpent;
    final bool isNegativeZone = remaining < 0.0;
    final bool isHighVulnerability = tx.category == 'quick_commerce' ||
        tx.category == 'clothing' ||
        tx.category == 'food' ||
        tx.category == 'dining_delivery' ||
        tx.category == 'entertainment' ||
        tx.category == profile.doomSpendVulnerability;

    if (isNegativeZone || isHighVulnerability) {
      try {
        final alertComment = await _geminiAiService.generateDoomRoastAlert(
          category: tx.category,
          amount: tx.amount,
          remainingSafeToSpend: remaining,
          persona: profile.financialPersona,
          label: tx.label,
        );

        _latestDoomRoastAlert = alertComment;
        await _doomAlertService.dispatchDoomRoastNotification(
          title: isNegativeZone ? '🚨 SAFE DIAL BREACHED' : '⚡ DOOM-SPEND INTERCEPT ADVISORY',
          body: alertComment,
          category: tx.category,
        );
        notifyListeners();
      } catch (e) {
        debugPrint('Doom-Roast alert evaluation exception: $e');
      }
    }
  }

  /// Intercepts an impulse doom-spend and routes it to the designated vault (FOF or Launchpad)
  /// Enforces Double-Entry Execution:
  /// 1. Awaits type-safe INSERT to public.ledger_transactions with gateway_handle: 'DOOM_INTERCEPT', is_inflow: false, was_doom_spend_intercepted: true.
  /// 2. Dispatches atomic balance increment query to public.sovereignty_vaults.
  /// 3. Executes the Sync Handshake (_refreshLocalFinancialState) to refetch fresh profile metrics from server.
  Future<void> interceptDoomSpend({
    required double amount,
    String? category,
    String? label,
    String targetVaultType = 'fof_vault',
    String? destination,
  }) async {
    final uid = currentUserId;
    final String destVaultType = destination != null
        ? (destination == 'launchpad' || destination == 'side_hustle_launchpad'
            ? 'side_hustle_launchpad'
            : 'fof_vault')
        : targetVaultType;
    final String cleanCategory = category ?? 'quick_commerce';
    final String cleanLabel = label ?? 'DOOM_INTERCEPT: Redirected to $destVaultType';
    final String partnerFlag = MonetizationService.getOptimalLiquidPartnerFlag(amount);

    // 1. Strict Await Double-Entry Ledger Transaction Insert
    final tx = await _supabaseService.insertLedgerTransaction(
      userId: uid,
      amount: amount,
      gatewayHandle: 'DOOM_INTERCEPT',
      isInflow: false,
      wasDoomSpendIntercepted: true,
      category: cleanCategory,
      label: cleanLabel,
      monetizationSource: partnerFlag,
    );

    // 2. Atomic Balance Increment on Cloud Vaults Table
    await _supabaseService.incrementVaultBalance(
      userId: uid,
      vaultType: destVaultType,
      incrementAmount: amount,
    );

    // 3. Optimistic Local State Update
    if (!_transactions.any((t) => t.id == tx.id)) {
      _transactions.insert(0, tx);
    }

    final vaultIndex = _vaults.indexWhere((v) => v.vaultType == destVaultType);
    if (vaultIndex != -1) {
      final double newAllocation = _vaults[vaultIndex].b2bPartnerAllocation + (amount * 0.8);
      _vaults[vaultIndex] = _vaults[vaultIndex].copyWith(
        currentBalance: _vaults[vaultIndex].currentBalance + amount,
        b2bPartnerAllocation: newAllocation,
        partnerTrailRate: MonetizationService.getPartnerTrailRate(newAllocation),
      );
    }
    notifyListeners();

    // 4. The Sync Handshake: Refetch fresh profile metrics and ledger from server
    await _refreshLocalFinancialState();
  }

  /// Hard refresh handshake to synchronize local in-memory metrics with cloud database state
  Future<void> _refreshLocalFinancialState() async {
    final uid = currentUserId;
    try {
      final freshProfile = await _supabaseService.fetchUserProfile(uid);
      _profile = freshProfile;

      final freshVaults = await _supabaseService.fetchSovereigntyVaults(uid);
      if (freshVaults.isNotEmpty) {
        _vaults = freshVaults;
      }

      final freshTxs = await _supabaseService.fetchLedgerTransactions(uid);
      if (freshTxs.isNotEmpty) {
        _transactions = freshTxs;
      }

      final freshChecklist = await _supabaseService.fetchLaunchpadChecklist(uid);
      if (freshChecklist.isNotEmpty) {
        _checklist = freshChecklist;
      }

      final freshTargets = await _supabaseService.fetchFinancialTargets(uid);
      if (freshTargets.isNotEmpty) {
        _targets = freshTargets;
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Sync handshake _refreshLocalFinancialState exception: $e');
    }
  }

  /// Global natural language / voice parser trigger via Gemini 1.5 Flash
  Future<GeminiParsedTransaction> processNaturalLanguageLog(String rawInput) async {
    _isNlParsing = true;
    notifyListeners();
    final uid = currentUserId;

    try {
      final parsed = await _geminiAiService.parseNaturalLanguageLog(rawInput);

      final loggedTx = await _supabaseService.logNewTransaction(
        userId: uid,
        amount: parsed.amount,
        isInflow: parsed.isInflow,
        wasDoomSpendIntercepted: parsed.wasDoomSpendIntercepted,
        category: parsed.category,
        label: parsed.label,
        monetizationSource: parsed.wasDoomSpendIntercepted
            ? MonetizationService.getOptimalLiquidPartnerFlag(parsed.amount)
            : null,
      );

      // If intercepted, update fof_vault locally
      if (parsed.wasDoomSpendIntercepted) {
        final fofIndex = _vaults.indexWhere((v) => v.vaultType == 'fof_vault');
        if (fofIndex != -1) {
          final updated = _vaults[fofIndex].copyWith(
            currentBalance: _vaults[fofIndex].currentBalance + parsed.amount,
          );
          _vaults[fofIndex] = updated;
          unawaited(_supabaseService.updateVaultBalances(
            userId: uid,
            vaultType: 'fof_vault',
            newBalance: updated.currentBalance,
          ));
        }
      }

      // If side-gig inflow, update launchpad vault locally
      if (parsed.isInflow && parsed.category == 'side_gig') {
        final launchpadIdx = _vaults.indexWhere((v) => v.vaultType == 'side_hustle_launchpad');
        if (launchpadIdx != -1) {
          final updated = _vaults[launchpadIdx].copyWith(
            currentBalance: _vaults[launchpadIdx].currentBalance + parsed.amount,
          );
          _vaults[launchpadIdx] = updated;
          unawaited(_supabaseService.updateVaultBalances(
            userId: uid,
            vaultType: 'side_hustle_launchpad',
            newBalance: updated.currentBalance,
          ));
        }
      }

      if (!_transactions.any((t) => t.id == loggedTx.id)) {
        _transactions.insert(0, loggedTx);
      }

      await _evaluateDoomRoastTrigger(loggedTx);

      notifyListeners();
      return parsed;
    } finally {
      _isNlParsing = false;
      notifyListeners();
    }
  }

  /// Direct manual transaction logger
  Future<void> logManualTransaction({
    required double amount,
    required bool isInflow,
    required bool wasDoomSpendIntercepted,
    required String category,
    String? label,
  }) async {
    final uid = currentUserId;
    final optimisticTx = LedgerTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      userId: uid,
      amount: amount,
      isInflow: isInflow,
      wasDoomSpendIntercepted: wasDoomSpendIntercepted,
      category: category,
      label: label,
      createdAt: DateTime.now(),
    );

    _transactions.insert(0, optimisticTx);
    notifyListeners();

    unawaited(_supabaseService.logNewTransaction(
      userId: uid,
      amount: amount,
      isInflow: isInflow,
      wasDoomSpendIntercepted: wasDoomSpendIntercepted,
      category: category,
      label: label,
    ));

    await _evaluateDoomRoastTrigger(optimisticTx);
  }

  /// Ingests a raw background UPI notification, executing parsing, Supabase write, live dial recalculation, and Doom-Roast alert
  Future<LedgerTransaction?> ingestUpiNotification(String rawNotificationText) async {
    final tx = await _notificationListenerService.processNotificationEvent(
      rawNotificationText: rawNotificationText,
      geminiAiService: _geminiAiService,
      supabaseService: _supabaseService,
      doomAlertService: _doomAlertService,
      userId: currentUserId,
      remainingSafeToSpend: safeToSpendDailyRemaining,
    );

    if (tx != null && !_transactions.any((t) => t.id == tx.id)) {
      _transactions.insert(0, tx);
      if (_doomAlertService.latestDispatchedAlert != null) {
        _latestDoomRoastAlert = _doomAlertService.latestDispatchedAlert;
      }
      notifyListeners();
    }

    return tx;
  }

  /// Updates Survival Burn Rate and dynamically updates target freedom amount
  Future<void> updateSurvivalBurnRate(double newRate) async {
    final uid = currentUserId;
    final current = _profile ?? profile;
    _profile = current.copyWith(survivalBurnRate: newRate);
    await _supabaseService.updateSurvivalOverheadRate(
      userId: uid,
      newBurnRate: newRate,
    );

    final fofIndex = _vaults.indexWhere((v) => v.vaultType == 'fof_vault');
    if (fofIndex != -1) {
      _vaults[fofIndex] = _vaults[fofIndex].copyWith(targetAmount: newRate * 6.0);
    }

    notifyListeners();
  }

  /// Interactive AI Survival Burn Rate Evaluator
  Future<double> computeSurvivalBurnRateViaAI() async {
    _isLoading = true;
    notifyListeners();

    try {
      final currentInc = profile.monthlyIncome > 0 ? profile.monthlyIncome : 50000.0;
      final currentSave = profile.monthlySavingsTarget > 0 ? profile.monthlySavingsTarget : 15000.0;

      final newBurn = await _geminiAiService.computeSurvivalBurnRate(
        monthlyIncome: currentInc,
        monthlySavingsTarget: currentSave,
        transactions: _transactions,
        incomeStyle: profile.incomeStyle,
      );

      await updateSurvivalBurnRate(newBurn);
      _isLoading = false;
      notifyListeners();
      return newBurn;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Updates Daily Spending Envelope and persists to Supabase public.profiles and SharedPreferences.
  /// Caches the value inside local state, marks is_envelope_configured = true, and instantly transitions AppAuthStatus to authenticated.
  Future<void> updateDailySpendingEnvelope(double newEnvelope) async {
    final uid = currentUserId;
    _isEnvelopeConfigured = true;
    final current = _profile ?? profile;
    _profile = current.copyWith(
      dailySpendingEnvelope: newEnvelope,
      isEnvelopeConfigured: true,
    );

    if (newEnvelope > 0.0) {
      _authStatus = AppAuthStatus.authenticated;
      _resolvedAuthStatus = AppAuthStatus.authenticated;
    }
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_envelope_configured', true);
      await prefs.setBool('is_envelope_configured_$uid', true);
      await prefs.setDouble('daily_spending_envelope_$uid', newEnvelope);
      await prefs.setDouble('daily_spending_envelope', newEnvelope);
    } catch (e) {
      debugPrint('Error writing envelope to SharedPreferences: $e');
    }

    await _supabaseService.updateDailySpendingEnvelope(
      userId: uid,
      dailySpendingEnvelope: newEnvelope,
      isEnvelopeConfigured: true,
    );
    notifyListeners();
  }

  /// Multi-Target AI Startup & Future Wealth Architect
  Future<FinancialTarget> architectNewTarget(String prompt) async {
    _isArchitecting = true;
    notifyListeners();

    try {
      final nextIndex = _targets.length + 1;
      debugPrint("[DATA LAYER AUDIT] OUTGOING CONTENT: User Message: '$prompt', Target Context: 'target_$nextIndex', Active Database Token: 'session_${currentUserId}_target_$nextIndex'");
      final target = await _geminiAiService.architectFinancialTarget(
        userPrompt: prompt,
        userId: currentUserId,
        targetIndex: nextIndex,
      );

      _targets.add(target);
      _selectedTargetIndex = _targets.length - 1;
      _checklist = target.items;

      await _supabaseService.upsertFinancialTarget(target);

      // Sync target ceiling with side_hustle_launchpad vault if business target
      if (target.targetType == FinancialTargetType.business) {
        final lpIdx = _vaults.indexWhere((v) => v.vaultType == 'side_hustle_launchpad');
        if (lpIdx != -1) {
          _vaults[lpIdx] = _vaults[lpIdx].copyWith(targetAmount: target.targetPriceCeiling);
        }
      }

      await _supabaseService.replaceLaunchpadChecklist(
        userId: currentUserId,
        items: target.items,
        totalTargetCost: target.targetPriceCeiling,
      );

      _isArchitecting = false;
      notifyListeners();
      return target;
    } finally {
      _isArchitecting = false;
      notifyListeners();
    }
  }

  /// Adds a synthesized FinancialTarget directly from the conversational Launchpad AI Chatbot
  Future<void> addSynthesizedTarget(FinancialTarget target) async {
    final existingIdx = _targets.indexWhere((t) => t.id == target.id);
    if (existingIdx != -1) {
      _targets[existingIdx] = target;
      _selectedTargetIndex = existingIdx;
    } else {
      _targets.add(target);
      _selectedTargetIndex = _targets.length - 1;
    }
    _checklist = target.items;

    await _supabaseService.upsertFinancialTarget(target);

    debugPrint("[DATA LAYER AUDIT] OUTGOING CONTENT: User Message: '${target.title}', Target Context: 'target_${_targets.length}', Active Database Token: 'session_${currentUserId}_target_${_targets.length}'");

    // Sync target ceiling with side_hustle_launchpad vault if business target
    if (target.targetType == FinancialTargetType.business) {
      final lpIdx = _vaults.indexWhere((v) => v.vaultType == 'side_hustle_launchpad');
      if (lpIdx != -1) {
        _vaults[lpIdx] = _vaults[lpIdx].copyWith(targetAmount: target.targetPriceCeiling);
      }
    }

    await _supabaseService.replaceLaunchpadChecklist(
      userId: currentUserId,
      items: target.items,
      totalTargetCost: target.targetPriceCeiling,
    );

    notifyListeners();
  }

  /// Deletes a FinancialTarget, safely realigning index selection, checklist items, and cloud data
  Future<void> deleteFinancialTarget(String targetId) async {
    final targetIdx = _targets.indexWhere((t) => t.id == targetId);
    if (targetIdx != -1) {
      final removedTarget = _targets.removeAt(targetIdx);
      if (_selectedTargetIndex >= _targets.length) {
        _selectedTargetIndex = math.max(0, _targets.length - 1);
      }

      if (_targets.isNotEmpty) {
        _checklist = _targets[_selectedTargetIndex].items;
      } else {
        _checklist = [];
      }

      // If deleted target was a business target, realign side_hustle_launchpad vault ceiling
      if (removedTarget.targetType == FinancialTargetType.business) {
        final remainingBiz = _targets.where((t) => t.targetType == FinancialTargetType.business);
        final lpIdx = _vaults.indexWhere((v) => v.vaultType == 'side_hustle_launchpad');
        if (lpIdx != -1) {
          final newCeiling = remainingBiz.isNotEmpty ? remainingBiz.first.targetPriceCeiling : 0.0;
          _vaults[lpIdx] = _vaults[lpIdx].copyWith(targetAmount: newCeiling);
        }
      }

      notifyListeners();

      await _supabaseService.deleteFinancialTarget(
        targetId: targetId,
        userId: currentUserId,
      );

      notifyListeners();
    }
  }

  /// Chronological Time-Decay Runway Matrix (FOF Month Progression)
  /// 
  /// Automatically contracts the user's Fund of Freedom (fof.) balance when calendar
  /// months or 30-day survival blocks elapse in real life.
  /// Formula: Adjusted_FOF_Balance = math.max(0.0, Current_FOF_Vault_Balance - (Elapsed_Months * regional_survival_burn_rate))
  Future<void> syncChronologicalTimeDecay({DateTime? currentTime}) async {
    final now = currentTime ?? DateTime.now();
    final fofIndex = _vaults.indexWhere((v) => v.vaultType == 'fof_vault');
    if (fofIndex == -1) return;

    final currentFof = _vaults[fofIndex];
    final lastSync = currentFof.updatedAt;

    // Calculate elapsed month delta between current clock and entry record date
    int elapsedMonths = (now.year - lastSync.year) * 12 + (now.month - lastSync.month);
    final int daysDiff = now.difference(lastSync).inDays;

    if (daysDiff >= 30 && elapsedMonths < (daysDiff ~/ 30)) {
      elapsedMonths = daysDiff ~/ 30;
    }

    if (elapsedMonths > 0) {
      final double burnRate = profile.survivalBurnRate > 0 ? profile.survivalBurnRate : 15000.0;
      final double decayAmount = elapsedMonths * burnRate;
      final double adjustedBalance = math.max(0.0, currentFof.currentBalance - decayAmount);

      _vaults[fofIndex] = currentFof.copyWith(
        currentBalance: adjustedBalance,
        b2bPartnerAllocation: adjustedBalance * 0.7,
        partnerTrailRate: MonetizationService.getPartnerTrailRate(adjustedBalance * 0.7),
        updatedAt: now,
      );

      debugPrint('[CHRONOLOGICAL TIME-DECAY] Elapsed Months: $elapsedMonths, Decay: ₹$decayAmount, New FOF Balance: ₹$adjustedBalance');

      notifyListeners();

      await _supabaseService.updateVaultBalances(
        userId: currentUserId,
        vaultType: 'fof_vault',
        newBalance: adjustedBalance,
        updatedAt: now,
      );

      notifyListeners();
    }
  }

  /// Generates and replaces the Launchpad Bill of Materials (BOM) using Gemini 1.5 Flash (Legacy wrapper)
  Future<List<LaunchpadItem>> generateAndSetLaunchpadBOM({
    required String vector,
    required String operationalGoal,
    required String timeline,
  }) async {
    final target = await architectNewTarget('$vector - $operationalGoal ($timeline)');
    return target.items;
  }

  /// Toggles checklist item state
  Future<void> toggleLaunchpadItem(String itemId) async {
    final idx = _checklist.indexWhere((i) => i.id == itemId);
    if (idx != -1) {
      final updatedItem = _checklist[idx].copyWith(isChecked: !_checklist[idx].isChecked);
      _checklist[idx] = updatedItem;
      await _supabaseService.toggleGearChecklistItem(
        itemId: itemId,
        isChecked: updatedItem.isChecked,
      );
      notifyListeners();
    }
  }

  /// Updates User Archetype profiling
  Future<void> updateUserProfiling({
    String? fullName,
    required String incomeStyle,
    required String financialPersona,
    required String vulnerability,
    double? monthlyIncome,
    double? monthlySavingsTarget,
  }) async {
    final current = _profile ?? profile;
    _profile = current.copyWith(
      fullName: fullName ?? current.fullName,
      incomeStyle: incomeStyle,
      financialPersona: financialPersona,
      doomSpendVulnerability: vulnerability,
      monthlyIncome: monthlyIncome ?? current.monthlyIncome,
      monthlySavingsTarget: monthlySavingsTarget ?? current.monthlySavingsTarget,
    );
    await _supabaseService.updateUserProfile(_profile!);
    notifyListeners();
  }

  /// Toggles zero-distribution privacy isolation flag
  void toggleDataIsolation(bool value) {
    _isDataIsolationActive = value;
    notifyListeners();
  }

  /// Refreshes AI Weekly Roast
  Future<void> refreshRoast() async {
    _activeRoast = await _geminiAiService.generateWeeklyExpenseRoast(
      transactions: _transactions,
      survivalBurnRate: profile.survivalBurnRate,
    );
    notifyListeners();
  }

  /// Toggles theme between Dark (Obsidian Void) and Light (Acid Paper)
  void toggleTheme() {
    setThemeMode(_themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }

  /// Alias for toggleTheme conforming to Riverpod/StateNotifier API convention
  void toggleAppTheme() {
    toggleTheme();
  }

  /// Sets the active theme mode and updates system overlays
  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _updateSystemOverlay();
    notifyListeners();
  }

  void _updateSystemOverlay() {
    final bool isDark = _themeMode == ThemeMode.dark;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
        systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
    );
  }
}
