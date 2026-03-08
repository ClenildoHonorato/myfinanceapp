import '../core/enums/transaction_type.dart';
import '../models/category_model.dart';
import '../services/supabase_service.dart';

class CategoryRepository {
  Future<List<CategoryModel>> fetchCategories() async {
    final response = await SupabaseService.client
        .from('categories')
        .select()
        .order('name');

    return response
        .map<CategoryModel>(
          (item) => CategoryModel.fromMap(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<List<CategoryModel>> fetchByType(TransactionType type) async {
    final categories = await fetchCategories();
    return categories.where((category) => category.type == type).toList();
  }
}
