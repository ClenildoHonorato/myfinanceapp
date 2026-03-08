import '../models/account_model.dart';
import '../services/supabase_service.dart';

class AccountRepository {
  Future<List<AccountModel>> fetchAccounts(String userId) async {
    final response = await SupabaseService.client
        .from('accounts')
        .select()
        .eq('user_id', userId)
        .order('name');

    return response
        .map<AccountModel>(
          (item) => AccountModel.fromMap(Map<String, dynamic>.from(item)),
        )
        .toList();
  }
}
