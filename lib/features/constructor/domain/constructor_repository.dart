import 'constructor_model.dart';
import 'constructor_detail_model.dart';

abstract interface class IConstructorRepository {
  Future<List<ConstructorModel>> getConstructors({String? query, String? season, bool forceRefresh = false});
  Future<ConstructorDetailModel> getConstructorDetails(String constructorId, {String? season, bool forceRefresh = false});
  Future<List<String>> getConstructorSeasons(String constructorId);
}
