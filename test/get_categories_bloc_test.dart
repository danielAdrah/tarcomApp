import 'package:flutter_test/flutter_test.dart';
import 'package:tarcom/features/products/domain/entities/categories_response_entity.dart';
import 'package:tarcom/features/products/domain/entities/category_entity.dart';
import 'package:tarcom/features/products/domain/repositories/categories_repository.dart';
import 'package:tarcom/features/products/domain/usecases/get_categories_use_case.dart';
import 'package:tarcom/features/products/presentation/bloc/bloc/get_categories_bloc.dart';

class _FakeCategoriesRepository implements CategoriesRepository {
  final List<(int?, int?)> requests = [];

  @override
  Future<CategoriesResponseEntity> getCategories({
    int? page,
    int? pageSize,
  }) async {
    requests.add((page, pageSize));
    final id = page ?? 1;
    return CategoriesResponseEntity(
      count: 2,
      next: id == 1 ? 'next' : null,
      previous: id == 1 ? null : 'previous',
      results: [_category(id)],
    );
  }
}

CategoryEntity _category(int id) => CategoryEntity(
  id: id,
  name: 'category$id',
  nameEn: 'category$id',
  nameAr: 'الفئة$id',
  internalName: 'category$id',
  image: '',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  test('loads and appends categories using successive pages', () async {
    final repository = _FakeCategoriesRepository();
    final bloc = GetCategoriesBloc(
      getCategoriesUseCase: GetCategoriesUseCase(repository),
    );
    addTearDown(bloc.close);

    final firstPageFuture = bloc.stream.firstWhere(
      (state) => state is GetCategoriesSuccess,
    );
    bloc.add(const GetCategoriesRequested(pageSize: 1));
    final firstPage = await firstPageFuture as GetCategoriesSuccess;

    expect(firstPage.categories.map((category) => category.id), [1]);
    expect(firstPage.hasMore, isTrue);

    final secondPageFuture = bloc.stream.firstWhere(
      (state) => state is GetCategoriesSuccess && !state.isLoadingMore,
    );
    bloc.add(const GetCategoriesLoadMoreRequested());
    final secondPage = await secondPageFuture as GetCategoriesSuccess;

    expect(secondPage.categories.map((category) => category.id), [1, 2]);
    expect(secondPage.hasMore, isFalse);
    expect(repository.requests, [(1, 1), (2, 1)]);
  });
}
