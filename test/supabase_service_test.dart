import 'package:flutter_test/flutter_test.dart';
import 'package:dooms_app/models/user_profile.dart';
import 'package:dooms_app/models/sovereignty_vault.dart';
import 'package:dooms_app/models/launchpad_item.dart';
import 'package:dooms_app/models/ledger_transaction.dart';
import 'package:dooms_app/services/supabase_service.dart';

void main() {
  group('dooms. PostgreSQL Models & Domain Serialization Tests', () {
    test('UserProfile serializes and deserializes cleanly via fromMap / toMap', () {
      final map = {
        'id': 'usr_001',
        'full_name': 'Zoya Akhtar',
        'income_style': 'freelance_gig',
        'financial_persona': 'hypebeast_spender',
        'doom_spend_vulnerability': 'quick_commerce',
        'survival_burn_rate': 22500.00,
        'created_at': '2026-08-19T00:00:00.000Z',
        'updated_at': '2026-08-19T00:00:00.000Z',
      };

      final profile = UserProfile.fromMap(map);
      expect(profile.id, 'usr_001');
      expect(profile.fullName, 'Zoya Akhtar');
      expect(profile.survivalBurnRate, 22500.00);

      final serialized = profile.toMap();
      expect(serialized['id'], 'usr_001');
      expect(serialized['full_name'], 'Zoya Akhtar');
      expect(serialized['survival_burn_rate'], 22500.00);
      expect(serialized['income_style'], 'freelance_gig');
    });

    test('SovereigntyVault computes months of freedom and trail bounty correctly', () {
      final map = {
        'id': 'vlt_001',
        'user_id': 'usr_001',
        'vault_type': 'fof_vault',
        'current_balance': 90000.00,
        'target_amount': 90000.00,
        'b2b_partner_allocation': 50000.00,
        'partner_trail_rate': 0.0075,
        'updated_at': '2026-08-19T00:00:00.000Z',
      };

      final vault = SovereigntyVault.fromMap(map);
      expect(vault.calculateMonthsOfFreedom(15000.0), 6.0);
      expect(vault.progressPercentage, 1.0);
      expect(vault.annualizedTrailBounty, 375.0); // 50000 * 0.0075
    });

    test('LaunchpadItem parses affiliate bounty properly', () {
      final map = {
        'id': 'item_01',
        'user_id': 'usr_001',
        'item_name': 'Shure MV7X Mic',
        'category': 'hardware',
        'estimated_cost': 20000.00,
        'is_checked': false,
        'affiliate_link': 'https://amzn.to/shure-mic',
        'bounty_payout_rate': 5.0,
        'created_at': '2026-08-19T00:00:00.000Z',
      };

      final item = LaunchpadItem.fromMap(map);
      expect(item.estimatedAffiliateBounty, 1000.0); // 20000 * 0.05
    });

    test('LedgerTransaction supports strict boolean flags and schema fromMap', () {
      final map = {
        'id': 'tx_01',
        'user_id': 'usr_001',
        'amount': 4500.00,
        'is_inflow': false,
        'was_doom_spend_intercepted': true,
        'category': 'clothing',
        'label': 'Intercepted Zara flash sale',
        'monetization_source': 'smart_fd_partner_0.75%',
        'created_at': '2026-08-19T00:00:00.000Z',
      };

      final tx = LedgerTransaction.fromMap(map);
      expect(tx.wasDoomSpendIntercepted, isTrue);
      expect(tx.isInflow, isFalse);
      expect(tx.amount, 4500.00);
      expect(tx.monetizationSource, 'smart_fd_partner_0.75%');
    });
  });

  group('SupabaseService Database Trigger & Mutation Logic Tests', () {
    late SupabaseService service;

    setUp(() {
      SupabaseService.resetLocalCache();
      service = SupabaseService();
    });

    tearDown(() {
      SupabaseService.resetLocalCache();
    });

    test('signUpWithEmail persists full_name in user metadata and fallback profile', () async {
      const email = 'rebel.operator@dooms.app';
      const password = 'passkey123456';
      const fullName = 'Kabir Sen';

      final res = await service.signUpWithEmail(
        email: email,
        password: password,
        fullName: fullName,
      );

      expect(res.user?.email, email);
      expect(res.user?.userMetadata?['full_name'], fullName);

      final profile = await service.fetchUserProfile(res.user!.id);
      expect(profile.fullName, fullName);
    });

    test('resetPasswordForEmail executes without crashing in offline mode', () async {
      await expectLater(
        service.resetPasswordForEmail('rebel@dooms.app'),
        completes,
      );
    });

    test('logNewTransaction executes Trigger Constraint A (Increments fof_vault on intercepted doom spend)', () async {
      const testUser = 'usr_test_trigger_a';
      final initialVaults = await service.fetchSovereigntyVaults(testUser);
      final initialFof = initialVaults.firstWhere((v) => v.vaultType == 'fof_vault');
      final double initialBalance = initialFof.currentBalance;

      const double interceptedAmount = 2500.00;
      await service.logNewTransaction(
        userId: testUser,
        amount: interceptedAmount,
        isInflow: false,
        wasDoomSpendIntercepted: true,
        category: 'clothing',
        label: 'Intercepted midnight drop',
      );

      final updatedVaults = await service.fetchSovereigntyVaults(testUser);
      final updatedFof = updatedVaults.firstWhere((v) => v.vaultType == 'fof_vault');
      expect(updatedFof.currentBalance, initialBalance + interceptedAmount);
    });

    test('logNewTransaction executes Trigger Constraint B (Increments side_hustle_launchpad on side_gig inflow)', () async {
      const testUser = 'usr_test_trigger_b';
      final initialVaults = await service.fetchSovereigntyVaults(testUser);
      final initialLaunchpad = initialVaults.firstWhere((v) => v.vaultType == 'side_hustle_launchpad');
      final double initialBalance = initialLaunchpad.currentBalance;

      const double gigAmount = 15000.00;
      await service.logNewTransaction(
        userId: testUser,
        amount: gigAmount,
        isInflow: true,
        wasDoomSpendIntercepted: false,
        category: 'side_gig',
        label: 'Upwork UI Design gig payment',
      );

      final updatedVaults = await service.fetchSovereigntyVaults(testUser);
      final updatedLaunchpad = updatedVaults.firstWhere((v) => v.vaultType == 'side_hustle_launchpad');
      expect(updatedLaunchpad.currentBalance, initialBalance + gigAmount);
    });

    test('updateSurvivalOverheadRate clamps and updates burn rate', () async {
      const testUser = 'usr_test_burn';
      await service.updateSurvivalOverheadRate(
        userId: testUser,
        newBurnRate: 35000.00,
      );

      final profile = await service.fetchUserProfile(testUser);
      expect(profile.survivalBurnRate, 35000.00);
    });

    test('toggleGearChecklistItem modifies checklist item completion state', () async {
      const testUser = 'usr_test_checklist';
      final checklist = await service.fetchLaunchpadChecklist(testUser);
      final firstItem = checklist.first;
      final bool newCheckState = !firstItem.isChecked;

      await service.toggleGearChecklistItem(
        itemId: firstItem.id,
        isChecked: newCheckState,
      );

      final updatedChecklist = await service.fetchLaunchpadChecklist(testUser);
      final updatedFirst = updatedChecklist.firstWhere((i) => i.id == firstItem.id);
      expect(updatedFirst.isChecked, newCheckState);
    });

    test('streamLedgerTransactions emits cold-start empty stream and updates after logNewTransaction', () async {
      const testUser = 'usr_test_stream';
      
      // Cold start check
      final initialStream = service.streamLedgerTransactions(testUser);
      final initialTxs = await initialStream.first;
      expect(initialTxs, isEmpty);

      // Log transaction
      await service.logNewTransaction(
        userId: testUser,
        amount: 850.0,
        isInflow: false,
        wasDoomSpendIntercepted: false,
        category: 'food',
        label: 'Coffee test',
      );

      final stream = service.streamLedgerTransactions(testUser);
      final transactions = await stream.first;
      expect(transactions, isNotEmpty);
      expect(transactions.first.amount, equals(850.0));
    });

    test('updateDailySpendingEnvelope persists custom daily envelope in user profile', () async {
      const testUser = 'usr_test_envelope';
      await service.updateDailySpendingEnvelope(
        userId: testUser,
        dailySpendingEnvelope: 2500.0,
      );

      final profile = await service.fetchUserProfile(testUser);
      expect(profile.dailySpendingEnvelope, equals(2500.0));
    });
  });
}
