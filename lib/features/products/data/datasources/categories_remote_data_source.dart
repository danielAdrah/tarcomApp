import '../models/categories_response_model.dart';

import '../../../../core/api/network/api_client.dart';
import '../../../../core/api/apiKeys/end_point.dart';

abstract class CategoriesRemoteDataSource {
  Future<CategoriesResponseModel> getCategories({int? page, int? pageSize});
}

//==-=-=-=-=-=-=-=-=-=-==

class CategoriesRemoteDataSourceImpl implements CategoriesRemoteDataSource {
  final ApiClient apiClient;

  const CategoriesRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<CategoriesResponseModel> getCategories({
    int? page,
    int? pageSize,
  }) async {
    final response = await apiClient.get(
      EndPoint.getCategories,
      queryParameters: {'page': ?page, 'page_size': ?pageSize},
    );

    return CategoriesResponseModel.fromJson(response);
  }
}
