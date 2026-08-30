import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';
import '../models/sovereignty_vault.dart';
import '../models/launchpad_item.dart';
import '../models/financial_target.dart';
import '../models/ledger_transaction.dart';
import '../core/constants/app_constants.dart';
import 'monetization_service.dart';

/// Supabase BaaS Client Layer & Offline In-Memory Fallback Cache Engine
class SupabaseService {
  static SupabaseClient? _client;
  static bool _isInitialized = false;

  /// Global local fallback in-memory state
  static UserProfile? _localFallbackProfile;
  static List<SovereigntyVault> _localFallbackVaults = [];
  static List<FinancialTarget> _localFallbackTargets = [];
  static List<LaunchpadItem> _localFallbackChecklist = [];
  static final List<LedgerTransaction> _localFallbackTransactions = [];
  static final Map<String, Map<String, dynamic>> _localFallbackChatSessions = {};
  static final Map<String, List<Map<String, dynamic>>> _localFallbackChatMessages = {};

  static void resetLocalCache() {
    _localFallbackProfile = null;
    _localFallbackVaults = [];
    _localFallbackTargets = [];
    _localFallbackChecklist = [];
    _localFallbackTransactions.clear();
    _localFallbackChatSessions.clear();
    _localFallbackChatMessages.clear();
  }

  /// Initializes Supabase Flutter BaaS engine
  static Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      const url = AppConstants.supabaseUrl;
      const anonKey = AppConstants.supabaseAnonKey;

      if (url.isNotEmpty &&
          anonKey.isNotEmpty &&
          !url.contains('YOUR_SUPABASE') &&
          !anonKey.contains('YOUR_SUPABASE')) {
        await Supabase.initialize(
          url: url,
          // ignore: deprecated_member_use
          anonKey: anonKey,
        );
        _client = Supabase.instance.client;
        _isInitialized = true;
        debugPrint('Supabase BaaS initialized successfully with PostgreSQL connection.');
      } else {
        debugPrint('Supabase credentials placeholder detected. Running in local fallback mode.');
      }
    } catch (e) {
      debugPrint('Supabase initialization exception (using local fallback engine): $e');
    }
  }

  /// Returns true if live Supabase network connection is established
  bool get isConnected => _client != null && _isInitialized;

  /// Current authenticated Supabase user ID or default offline local user
  String? get currentUserId =>
      _client?.auth.currentUser?.id ?? _localFallbackProfile?.id ?? '00000000-0000-0000-0000-000000000001';

  /// Current authenticated Supabase User
  User? get currentUser => _client?.auth.currentUser;

  // ---------------------------------------------------------------------------
  // 1. Authentication Lifecycle
  // ---------------------------------------------------------------------------

  /// Signs in using native Google OAuth portal
  Future<bool> signInWithGoogle() async {
    if (isConnected) {
      try {
        return await _client!.auth.signInWithOAuth(OAuthProvider.google);
      } catch (e) {
        debugPrint('Supabase signInWithGoogle exception: $e');
      }
    }
    return true; // Fallback mock success
  }

  /// Authenticates using email credentials
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (isConnected) {
      try {
        return await _client!.auth.signInWithPassword(
          email: email,
          password: password,
        );
      } catch (e) {
        debugPrint('Supabase signInWithEmail error: $e');
        rethrow;
      }
    }
    // Offline simulation
    final user = User(
      id: '00000000-0000-0000-0000-000000000001',
      appMetadata: {},
      userMetadata: {'full_name': email.split('@').first},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
      email: email,
    );
    _localFallbackProfile = _getLocalProfile(user.id).copyWith(
      fullName: email.split('@').first,
    );
    return AuthResponse(
      session: Session(accessToken: 'mock_token', tokenType: 'bearer', user: user),
      user: user,
    );
  }

  /// Registers a new user with email credentials
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
  }) async {
    if (isConnected) {
      try {
        return await _client!.auth.signUp(
          email: email,
          password: password,
          data: {'full_name': fullName ?? email.split('@').first},
        );
      } catch (e) {
        debugPrint('Supabase signUpWithEmail error: $e');
        rethrow;
      }
    }
    // Offline simulation
    final effectiveName = fullName ?? email.split('@').first;
    final user = User(
      id: '00000000-0000-0000-0000-000000000001',
      appMetadata: {},
      userMetadata: {'full_name': effectiveName},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
      email: email,
    );
    _localFallbackProfile = _getLocalProfile(user.id).copyWith(
      fullName: effectiveName,
    );
    return AuthResponse(
      session: Session(accessToken: 'mock_token', tokenType: 'bearer', user: user),
      user: user,
    );
  }

  /// Dispatches password reset email
  Future<void> resetPasswordForEmail(String email) async {
    if (isConnected) {
      try {
        await _client!.auth.resetPasswordForEmail(email);
      } catch (e) {
        debugPrint('Supabase resetPasswordForEmail error: $e');
        rethrow;
      }
    }
  }

  /// Terminates current authenticated user session
  Future<void> signOut() async {
    if (isConnected) {
      try {
        await _client!.auth.signOut();
      } catch (e) {
        debugPrint('Supabase signOut error: $e');
      }
    }
    _localFallbackTransactions.clear();
  }

  // ---------------------------------------------------------------------------
  // 2. Profile, Vaults & Checklist Queries
  // ---------------------------------------------------------------------------

  /// Fetches User Profile data
  Future<UserProfile> fetchUserProfile(String userId) async {
    if (isConnected) {
      try {
        final response = await _client!
            .from('profiles')
            .select()
            .eq('id', userId)
            .maybeSingle();

        if (response != null) {
          final profile = UserProfile.fromMap(response);
          _localFallbackProfile = profile;
          return profile;
        }
      } catch (e) {
        debugPrint('Supabase fetchUserProfile error: $e');
      }
    }
    return _getLocalProfile(userId);
  }

  /// Updates User Profile record with optimistic local cache update
  Future<void> updateUserProfile(UserProfile profile) async {
    _localFallbackProfile = profile;
    if (isConnected) {
      try {
        await _client!.from('profiles').upsert(profile.toMap());
      } catch (e) {
        debugPrint('Supabase profile update error: $e');
      }
    }
  }

  /// Upserts initial profiled user data and provisions default sovereignty vaults
  Future<void> upsertInitialProfile(UserProfile profile) async {
    _localFallbackProfile = profile;

    // Seed default vaults
    final defaultFof = SovereigntyVault(
      id: 'vault_fof_${profile.id}',
      userId: profile.id,
      vaultType: 'fof_vault',
      currentBalance: 0.0,
      targetAmount: profile.survivalBurnRate * 6.0,
      b2bPartnerAllocation: 0.0,
      partnerTrailRate: 0.0075,
      updatedAt: DateTime.now(),
    );

    final defaultLaunchpad = SovereigntyVault(
      id: 'vault_launchpad_${profile.id}',
      userId: profile.id,
      vaultType: 'side_hustle_launchpad',
      currentBalance: 0.0,
      targetAmount: 120000.0,
      b2bPartnerAllocation: 0.0,
      partnerTrailRate: 0.0050,
      updatedAt: DateTime.now(),
    );

    _localFallbackVaults = [defaultFof, defaultLaunchpad];

    if (isConnected) {
      try {
        await _client!.from('profiles').upsert(profile.toMap());
        await _client!.from('sovereignty_vaults').upsert([
          defaultFof.toMap(),
          defaultLaunchpad.toMap(),
        ]);
      } catch (e) {
        debugPrint('Supabase upsertInitialProfile error: $e');
      }
    }
  }

  /// Fetches Sovereignty Vaults (Fund of Freedom & Side-Hustle Launchpad)
  Future<List<SovereigntyVault>> fetchSovereigntyVaults(String userId) async {
    if (isConnected) {
      try {
        final response = await _client!
            .from('sovereignty_vaults')
            .select()
            .eq('user_id', userId);
        final vaults = (response as List).map((json) => SovereigntyVault.fromMap(json)).toList();
        if (vaults.isNotEmpty) {
          _localFallbackVaults = List.from(vaults);
          return List.from(vaults);
        }
      } catch (e) {
        debugPrint('Supabase fetchSovereigntyVaults error: $e');
      }
    }
    return List.from(_getLocalVaults(userId));
  }

  /// Fetches Side-Hustle Launchpad Bill of Materials (BOM) Checklist
  Future<List<LaunchpadItem>> fetchLaunchpadChecklist(String userId) async {
    if (isConnected) {
      try {
        final response = await _client!
            .from('launchpad_checklist')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: true);
        final list = (response as List).map((json) => LaunchpadItem.fromMap(json)).toList();
        if (list.isNotEmpty) {
          _localFallbackChecklist = List.from(list);
          return List.from(list);
        }
      } catch (e) {
        debugPrint('Supabase fetchLaunchpadChecklist error: $e');
      }
    }
    return List.from(_getLocalChecklist(userId));
  }

  /// Replaces the entire Launchpad BOM checklist in the database
  Future<void> replaceLaunchpadChecklist({
    required String userId,
    required List<LaunchpadItem> items,
    required double totalTargetCost,
  }) async {
    _localFallbackChecklist = List.from(items);
    final launchpadIdx = _localFallbackVaults.indexWhere((v) => v.vaultType == 'side_hustle_launchpad');
    if (launchpadIdx != -1) {
      _localFallbackVaults[launchpadIdx] = _localFallbackVaults[launchpadIdx].copyWith(targetAmount: totalTargetCost);
    }

    if (isConnected) {
      try {
        await _client!.from('launchpad_checklist').delete().eq('user_id', userId);
        if (items.isNotEmpty) {
          final maps = items.map((i) => i.toMap()).toList();
          await _client!.from('launchpad_checklist').insert(maps);
        }
        await _client!
            .from('sovereignty_vaults')
            .update({
              'target_amount': totalTargetCost,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', userId)
            .eq('vault_type', 'side_hustle_launchpad');
      } catch (e) {
        debugPrint('Supabase replaceLaunchpadChecklist error: $e');
      }
    }
  }

  /// Updates the user's survival burn rate in public.profiles and recalculates target on fof_vault
  Future<void> updateSurvivalOverheadRate({
    required String userId,
    required double newBurnRate,
  }) async {
    final cleanBurn = newBurnRate < 0 ? 0.0 : newBurnRate;
    _localFallbackProfile = _getLocalProfile(userId).copyWith(survivalBurnRate: cleanBurn);
    final fofIdx = _localFallbackVaults.indexWhere((v) => v.vaultType == 'fof_vault');
    if (fofIdx != -1) {
      _localFallbackVaults[fofIdx] = _localFallbackVaults[fofIdx].copyWith(targetAmount: cleanBurn * 6.0);
    }

    if (isConnected) {
      try {
        await _client!
            .from('profiles')
            .update({
              'survival_burn_rate': cleanBurn,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', userId);

        await _client!
            .from('sovereignty_vaults')
            .update({
              'target_amount': cleanBurn * 6.0,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', userId)
            .eq('vault_type', 'fof_vault');
      } catch (e) {
        debugPrint('Supabase updateSurvivalOverheadRate error: $e');
      }
    }
  }

  /// Updates the user's daily spending envelope in public.profiles
  Future<void> updateDailySpendingEnvelope({
    required String userId,
    required double dailySpendingEnvelope,
    bool isEnvelopeConfigured = true,
  }) async {
    final cleanEnvelope = dailySpendingEnvelope < 0 ? 0.0 : dailySpendingEnvelope;
    _localFallbackProfile = _getLocalProfile(userId).copyWith(
      dailySpendingEnvelope: cleanEnvelope,
      isEnvelopeConfigured: isEnvelopeConfigured,
    );

    if (isConnected) {
      try {
        await _client!
            .from('profiles')
            .update({
              'daily_spending_envelope': cleanEnvelope,
              'is_envelope_configured': isEnvelopeConfigured,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', userId);
      } catch (e) {
        debugPrint('Supabase updateDailySpendingEnvelope error: $e');
      }
    }
  }

  /// Toggles checklist item state with instant attribution retention
  Future<void> toggleGearChecklistItem({
    required String itemId,
    required bool isChecked,
  }) async {
    _getLocalChecklist('default_user');
    final idx = _localFallbackChecklist.indexWhere((i) => i.id == itemId);
    if (idx != -1) {
      _localFallbackChecklist[idx] = _localFallbackChecklist[idx].copyWith(isChecked: isChecked);
    }

    if (isConnected) {
      try {
        await _client!
            .from('launchpad_checklist')
            .update({'is_checked': isChecked})
            .eq('id', itemId);
      } catch (e) {
        debugPrint('Supabase toggleGearChecklistItem error: $e');
      }
    }
  }

  /// Updates sovereignty vault capital balances
  Future<void> updateVaultBalances({
    required String userId,
    required String vaultType,
    required double newBalance,
    DateTime? updatedAt,
  }) async {
    final cleanBalance = newBalance < 0 ? 0.0 : newBalance;
    final syncTime = updatedAt ?? DateTime.now();
    _getLocalVaults(userId);
    final idx = _localFallbackVaults.indexWhere((v) => v.vaultType == vaultType);
    if (idx != -1) {
      _localFallbackVaults[idx] = _localFallbackVaults[idx].copyWith(
        currentBalance: cleanBalance,
        b2bPartnerAllocation: cleanBalance * 0.7,
        partnerTrailRate: MonetizationService.getPartnerTrailRate(cleanBalance * 0.7),
        updatedAt: syncTime,
      );
    }

    if (isConnected) {
      try {
        await _client!
            .from('sovereignty_vaults')
            .update({
              'current_balance': cleanBalance,
              'b2b_partner_allocation': cleanBalance * 0.7,
              'partner_trail_rate': MonetizationService.getPartnerTrailRate(cleanBalance * 0.7),
              'updated_at': syncTime.toIso8601String(),
            })
            .eq('user_id', userId)
            .eq('vault_type', vaultType);
      } catch (e) {
        debugPrint('Supabase updateVaultBalances error: $e');
      }
    }
  }

  /// Fetches financial targets isolated by user_id from public.financial_targets
  Future<List<FinancialTarget>> fetchFinancialTargets(String userId) async {
    if (isConnected) {
      try {
        final response = await _client!
            .from('financial_targets')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: true);
        final list = (response as List).map((json) => FinancialTarget.fromMap(json)).toList();
        if (list.isNotEmpty) {
          _localFallbackTargets = List.from(list);
          return List.from(list);
        }
      } catch (e) {
        debugPrint('Supabase fetchFinancialTargets error: $e');
      }
    }
    return List.from(_localFallbackTargets.where((t) => t.userId == userId || t.userId == 'default_user' || _localFallbackTargets.length == 1));
  }

  /// Upserts a FinancialTarget record into public.financial_targets
  Future<void> upsertFinancialTarget(FinancialTarget target) async {
    final idx = _localFallbackTargets.indexWhere((t) => t.id == target.id);
    if (idx != -1) {
      _localFallbackTargets[idx] = target;
    } else {
      _localFallbackTargets.add(target);
    }

    if (isConnected) {
      try {
        await _client!.from('financial_targets').upsert(target.toMap());
      } catch (e) {
        debugPrint('Supabase upsertFinancialTarget error: $e');
      }
    }
  }

  /// Deletes a Financial Target and purges associated checklist items and roadmap slate
  Future<void> deleteFinancialTarget({
    required String targetId,
    required String userId,
  }) async {
    _localFallbackTargets.removeWhere((t) => t.id == targetId);
    _localFallbackChecklist.removeWhere((item) => item.id.startsWith(targetId));

    if (isConnected) {
      try {
        await _client!
            .from('launchpad_checklist')
            .delete()
            .eq('user_id', userId);

        try {
          await _client!
              .from('financial_targets')
              .delete()
              .eq('id', targetId)
              .eq('user_id', userId);
        } catch (_) {}
      } catch (e) {
        debugPrint('Supabase deleteFinancialTarget error: $e');
      }
    }
  }

  /// Increments sovereignty vault current balance by a specified positive amount
  Future<double> incrementVaultBalance({
    required String userId,
    required String vaultType,
    required double incrementAmount,
  }) async {
    final cleanIncrement = incrementAmount.abs();
    _getLocalVaults(userId);
    final idx = _localFallbackVaults.indexWhere((v) => v.vaultType == vaultType);
    double updatedBalance = cleanIncrement;

    if (idx != -1) {
      updatedBalance = _localFallbackVaults[idx].currentBalance + cleanIncrement;
      _localFallbackVaults[idx] = _localFallbackVaults[idx].copyWith(
        currentBalance: updatedBalance,
        b2bPartnerAllocation: _localFallbackVaults[idx].b2bPartnerAllocation + (cleanIncrement * 0.8),
        partnerTrailRate: MonetizationService.getPartnerTrailRate(
          _localFallbackVaults[idx].b2bPartnerAllocation + (cleanIncrement * 0.8),
        ),
      );
    }

    if (isConnected) {
      try {
        final existing = await _client!
            .from('sovereignty_vaults')
            .select('current_balance, b2b_partner_allocation')
            .eq('user_id', userId)
            .eq('vault_type', vaultType)
            .maybeSingle();

        final current = (existing?['current_balance'] as num?)?.toDouble() ?? 0.0;
        final currentAlloc = (existing?['b2b_partner_allocation'] as num?)?.toDouble() ?? 0.0;
        final newAlloc = currentAlloc + (cleanIncrement * 0.8);
        updatedBalance = current + cleanIncrement;

        await _client!.from('sovereignty_vaults').update({
          'current_balance': updatedBalance,
          'b2b_partner_allocation': newAlloc,
          'partner_trail_rate': MonetizationService.getPartnerTrailRate(newAlloc),
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('user_id', userId).eq('vault_type', vaultType);
      } catch (e) {
        debugPrint('Supabase incrementVaultBalance error: $e');
      }
    }

    return updatedBalance;
  }

  /// Overwrites target_amount on sovereignty_vaults for the specified vaultType (e.g. side_hustle_launchpad)
  Future<void> updateVaultTargetAmount({
    required String userId,
    required String vaultType,
    required double newTargetAmount,
  }) async {
    final cleanTarget = newTargetAmount < 0 ? 0.0 : newTargetAmount;
    _getLocalVaults(userId);
    final idx = _localFallbackVaults.indexWhere((v) => v.vaultType == vaultType);
    if (idx != -1) {
      _localFallbackVaults[idx] = _localFallbackVaults[idx].copyWith(targetAmount: cleanTarget);
    }

    if (isConnected) {
      try {
        await _client!
            .from('sovereignty_vaults')
            .update({
              'target_amount': cleanTarget,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', userId)
            .eq('vault_type', vaultType);
      } catch (e) {
        debugPrint('Supabase updateVaultTargetAmount error: $e');
      }
    }
  }

  // ---------------------------------------------------------------------------
  // 3. Launchpad Chatbot Multi-Turn Context Persistence
  // ---------------------------------------------------------------------------

  /// Fetches or provisions an active chat session row in public.launchpad_chat_sessions
  Future<String> getOrCreateLaunchpadChatSession({
    required String userId,
    int targetIndex = 1,
    String? title,
  }) async {
    if (isConnected) {
      try {
        final existing = await _client!
            .from('launchpad_chat_sessions')
            .select()
            .eq('user_id', userId)
            .eq('target_index', targetIndex)
            .order('updated_at', ascending: false)
            .limit(1)
            .maybeSingle();

        if (existing != null && existing['id'] != null) {
          return existing['id'] as String;
        }

        final inserted = await _client!
            .from('launchpad_chat_sessions')
            .insert({
              'user_id': userId,
              'target_index': targetIndex,
              'title': title ?? 'Target $targetIndex Session',
              'is_locked': false,
              'created_at': DateTime.now().toIso8601String(),
              'updated_at': DateTime.now().toIso8601String(),
            })
            .select()
            .single();

        return inserted['id'] as String;
      } catch (e) {
        debugPrint('Supabase getOrCreateLaunchpadChatSession error: $e');
      }
    }

    // Local in-memory session fallback
    final localKey = '${userId}_target_$targetIndex';
    if (!_localFallbackChatSessions.containsKey(localKey)) {
      _localFallbackChatSessions[localKey] = {
        'id': 'session_${DateTime.now().millisecondsSinceEpoch}',
        'user_id': userId,
        'target_index': targetIndex,
        'title': title ?? 'Target $targetIndex Session',
        'is_locked': false,
        'created_at': DateTime.now().toIso8601String(),
      };
    }
    return _localFallbackChatSessions[localKey]!['id'] as String;
  }

  /// Fetches conversation messages from public.launchpad_chat_messages
  Future<List<Map<String, dynamic>>> fetchLaunchpadChatMessages(String sessionId) async {
    if (isConnected) {
      try {
        final response = await _client!
            .from('launchpad_chat_messages')
            .select()
            .eq('session_id', sessionId)
            .order('created_at', ascending: true);

        return List<Map<String, dynamic>>.from(response);
      } catch (e) {
        debugPrint('Supabase fetchLaunchpadChatMessages error: $e');
      }
    }

    return _localFallbackChatMessages[sessionId] ?? [];
  }

  /// Persists a single chat message to public.launchpad_chat_messages
  Future<void> saveLaunchpadChatMessage({
    required String sessionId,
    required String userId,
    required String messageId,
    required String text,
    required bool isUser,
    bool isLocked = false,
    Map<String, dynamic>? finalizedTargetJson,
  }) async {
    final msgMap = {
      'id': messageId,
      'session_id': sessionId,
      'user_id': userId,
      'text': text,
      'is_user': isUser,
      'is_locked': isLocked,
      'finalized_target': finalizedTargetJson,
      'created_at': DateTime.now().toIso8601String(),
    };

    if (!_localFallbackChatMessages.containsKey(sessionId)) {
      _localFallbackChatMessages[sessionId] = [];
    }
    _localFallbackChatMessages[sessionId]!.add(msgMap);

    if (isConnected) {
      try {
        await _client!.from('launchpad_chat_messages').insert(msgMap);
        await _client!.from('launchpad_chat_sessions').update({
          'updated_at': DateTime.now().toIso8601String(),
          if (isLocked) 'is_locked': true,
          if (finalizedTargetJson != null) 'finalized_target': finalizedTargetJson,
        }).eq('id', sessionId);
      } catch (e) {
        debugPrint('Supabase saveLaunchpadChatMessage error: $e');
      }
    }
  }

  /// Updates chat session status and finalized target
  Future<void> updateLaunchpadChatSession({
    required String sessionId,
    required bool isLocked,
    Map<String, dynamic>? finalizedTargetJson,
  }) async {
    if (isConnected) {
      try {
        await _client!.from('launchpad_chat_sessions').update({
          'is_locked': isLocked,
          if (finalizedTargetJson != null) 'finalized_target': finalizedTargetJson,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', sessionId);
      } catch (e) {
        debugPrint('Supabase updateLaunchpadChatSession error: $e');
      }
    }
  }

  Future<void> recordTransaction(LedgerTransaction tx) async {
    _applyLocalTriggerLogic(tx);
    if (isConnected) {
      try {
        await _client!.from('ledger_transactions').insert(tx.toMap());
      } catch (e) {
        debugPrint('Supabase recordTransaction insert error: $e');
      }
    }
  }

  // ---------------------------------------------------------------------------
  // 4. Local Trigger & Fallback Cache Engine
  // ---------------------------------------------------------------------------

  void _applyLocalTriggerLogic(LedgerTransaction tx) {
    _localFallbackTransactions.insert(0, tx);
    _getLocalVaults(tx.userId);

    // Trigger Constraint A: was_doom_spend_intercepted -> Increment fof_vault
    if (tx.wasDoomSpendIntercepted) {
      final fofIdx = _localFallbackVaults.indexWhere((v) => v.vaultType == 'fof_vault');
      if (fofIdx != -1) {
        final newBalance = _localFallbackVaults[fofIdx].currentBalance + tx.amount;
        _localFallbackVaults[fofIdx] = _localFallbackVaults[fofIdx].copyWith(
          currentBalance: newBalance,
          b2bPartnerAllocation: _localFallbackVaults[fofIdx].b2bPartnerAllocation + (tx.amount * 0.8),
          partnerTrailRate: MonetizationService.getPartnerTrailRate(
            _localFallbackVaults[fofIdx].b2bPartnerAllocation + (tx.amount * 0.8),
          ),
        );
      }
    }

    // Trigger Constraint B: is_inflow && category == 'side_gig' -> Increment side_hustle_launchpad
    if (tx.isInflow && tx.category == 'side_gig') {
      final launchpadIdx = _localFallbackVaults.indexWhere((v) => v.vaultType == 'side_hustle_launchpad');
      if (launchpadIdx != -1) {
        final newBalance = _localFallbackVaults[launchpadIdx].currentBalance + tx.amount;
        _localFallbackVaults[launchpadIdx] = _localFallbackVaults[launchpadIdx].copyWith(
          currentBalance: newBalance,
          b2bPartnerAllocation: _localFallbackVaults[launchpadIdx].b2bPartnerAllocation + (tx.amount * 0.8),
          partnerTrailRate: MonetizationService.getPartnerTrailRate(
            _localFallbackVaults[launchpadIdx].b2bPartnerAllocation + (tx.amount * 0.8),
          ),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // 5. Historical Ledger & Streaming
  // ---------------------------------------------------------------------------

  /// Fetches historical transaction logs from public.ledger_transactions
  Future<List<LedgerTransaction>> fetchLedgerTransactions(String userId) async {
    if (isConnected) {
      try {
        final response = await _client!
            .from('ledger_transactions')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: false);
        final list = (response as List).map((json) => LedgerTransaction.fromMap(json)).toList();
        if (list.isNotEmpty) {
          _localFallbackTransactions.clear();
          _localFallbackTransactions.addAll(list);
          return List.from(list);
        }
      } catch (e) {
        debugPrint('Supabase fetchLedgerTransactions error: $e');
      }
    }
    return List.from(_getLocalTransactions(userId));
  }

  /// Streams real-time inserts to public.ledger_transactions for dynamic reactivity
  Stream<List<LedgerTransaction>> streamLedgerTransactions(String userId) {
    if (isConnected) {
      try {
        return _client!
            .from('ledger_transactions')
            .stream(primaryKey: ['id'])
            .eq('user_id', userId)
            .order('created_at', ascending: false)
            .map((list) => list.map((json) => LedgerTransaction.fromMap(json)).toList());
      } catch (e) {
        debugPrint('Supabase real-time stream subscription error: $e');
      }
    }
    return Stream.value(List.from(_getLocalTransactions(userId)));
  }

  /// Inserts an immutable ledger transaction row into public.ledger_transactions
  Future<LedgerTransaction> insertLedgerTransaction({
    required String userId,
    required double amount,
    String gatewayHandle = 'DOOM_INTERCEPT',
    bool isInflow = false,
    bool wasDoomSpendIntercepted = true,
    String category = 'quick_commerce',
    String? label,
    String? monetizationSource,
  }) async {
    _getLocalVaults(userId);
    final tx = LedgerTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      amount: amount,
      gatewayHandle: gatewayHandle,
      isInflow: isInflow,
      wasDoomSpendIntercepted: wasDoomSpendIntercepted,
      category: category,
      label: label ?? 'DOOM_INTERCEPT',
      monetizationSource: monetizationSource,
      createdAt: DateTime.now(),
    );

    _localFallbackTransactions.insert(0, tx);

    if (isConnected) {
      try {
        await _client!.from('ledger_transactions').insert({
          'id': tx.id,
          'user_id': userId,
          'amount': amount,
          'gateway_handle': gatewayHandle,
          'is_inflow': isInflow,
          'was_doom_spend_intercepted': wasDoomSpendIntercepted,
          'category': category,
          'label': tx.label,
          'monetization_source': monetizationSource,
          'created_at': tx.createdAt.toIso8601String(),
        });
      } catch (e) {
        debugPrint('Supabase insertLedgerTransaction error: $e');
      }
    }

    return tx;
  }

  /// Logs a newly parsed or intercepted transaction to the Supabase database
  Future<LedgerTransaction> logNewTransaction({
    required String userId,
    required double amount,
    required bool isInflow,
    required bool wasDoomSpendIntercepted,
    required String category,
    String? label,
    String? monetizationSource,
  }) async {
    _getLocalVaults(userId);
    final tx = LedgerTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      amount: amount,
      gatewayHandle: wasDoomSpendIntercepted ? 'DOOM_INTERCEPT' : 'MANUAL',
      isInflow: isInflow,
      wasDoomSpendIntercepted: wasDoomSpendIntercepted,
      category: category,
      label: label ?? (isInflow ? 'Capital Inflow' : 'Expense ($category)'),
      monetizationSource: monetizationSource,
      createdAt: DateTime.now(),
    );

    _applyLocalTriggerLogic(tx);

    if (isConnected) {
      try {
        await _client!.from('ledger_transactions').insert(tx.toMap());
      } catch (e) {
        debugPrint('Supabase logNewTransaction error: $e');
      }
    }

    return tx;
  }

  // ---------------------------------------------------------------------------
  // Local Seed Fallback Methods
  // ---------------------------------------------------------------------------

  UserProfile _getLocalProfile(String userId) {
    return _localFallbackProfile ??= UserProfile(
      id: userId,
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
  }

  List<SovereigntyVault> _getLocalVaults(String userId) {
    if (_localFallbackVaults.isNotEmpty) return List.from(_localFallbackVaults);

    final profile = _getLocalProfile(userId);
    final fof = SovereigntyVault(
      id: 'vault_fof_local',
      userId: userId,
      vaultType: 'fof_vault',
      currentBalance: 51200.0,
      targetAmount: profile.survivalBurnRate * 6.0,
      b2bPartnerAllocation: 35000.0,
      partnerTrailRate: 0.0075,
      updatedAt: DateTime.now(),
    );

    final launchpad = SovereigntyVault(
      id: 'vault_launchpad_local',
      userId: userId,
      vaultType: 'side_hustle_launchpad',
      currentBalance: 45000.0,
      targetAmount: 120000.0,
      b2bPartnerAllocation: 15000.0,
      partnerTrailRate: 0.0050,
      updatedAt: DateTime.now(),
    );

    _localFallbackVaults = [fof, launchpad];
    return List.from(_localFallbackVaults);
  }

  List<LaunchpadItem> _getLocalChecklist(String userId) {
    if (_localFallbackChecklist.isNotEmpty) return List.from(_localFallbackChecklist);
    _localFallbackChecklist = [
      LaunchpadItem(
        id: 'item_local_1',
        userId: userId,
        itemName: 'Espresso Machine (La Marzocco Linea Mini)',
        estimatedCost: 450000.0,
        isChecked: false,
        affiliateLink: 'https://amazon.in/dp/B08XYZ?tag=dooms-21',
        createdAt: DateTime.now(),
      ),
      LaunchpadItem(
        id: 'item_local_2',
        userId: userId,
        itemName: 'Commercial Grinder (Mahlkönig EK43)',
        estimatedCost: 220000.0,
        isChecked: true,
        affiliateLink: 'https://amazon.in/dp/B09ABC?tag=dooms-21',
        createdAt: DateTime.now(),
      ),
    ];
    return List.from(_localFallbackChecklist);
  }

  List<LedgerTransaction> _getLocalTransactions(String userId) {
    return List.from(_localFallbackTransactions);
  }
}
