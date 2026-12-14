import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/api/errors/api_excptions.dart';
import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/categories_response_entity.dart';
import '../../../domain/usecases/get_categories_use_case.dart';

part 'get_categories_event.dart';
part 'get_categories_state.dart';

class GetCategoriesBloc extends Bloc<GetCategoriesEvent, GetCategoriesState> {
  final GetCategoriesUseCase getCategoriesUseCase;
  int _pageSize = 10;
  int _currentPage = 1;
  int _count = 0;
  List<CategoryEntity> _accumulated = const [];

  GetCategoriesBloc({required this.getCategoriesUseCase})
    : super(GetCategoriesInitial()) {
    on<GetCategoriesRequested>(_onGetCategoriesRequested);
    on<GetCategoriesRefreshRequested>(_onGetCategoriesRefreshRequested);
    on<GetCategoriesLoadMoreRequested>(_onLoadMoreRequested);
    on<GetCategoriesReset>(_onGetCategoriesReset);
  }

  Future<void> _onGetCategoriesRequested(
    GetCategoriesRequested event,
    Emitter<GetCategoriesState> emit,
  ) async {
    _pageSize = event.pageSize ?? 10;
    await _fetchFirstPage(emit);
  }

  Future<void> _onGetCategoriesRefreshRequested(
    GetCategoriesRefreshRequested event,
    Emitter<GetCategoriesState> emit,
  ) async {
    await _fetchFirstPage(emit);
  }

  Future<void> _fetchFirstPage(Emitter<GetCategoriesState> emit) async {
    emit(const GetCategoriesLoading());

    try {
      final response = await _fetch(page: 1);
      _currentPage = 1;
      _accumulated = response.results;
      _count = response.count;

      emit(_successState());
    } on ApiException catch (e) {
      emit(GetCategoriesFailure(message: e.message, exception: e));
    } catch (_) {
      emit(
        const GetCategoriesFailure(
          message: 'حدث خطأ غير متوقع. حاول مرة أخرى.',
        ),
      );
    }
  }

  Future<void> _onLoadMoreRequested(
    GetCategoriesLoadMoreRequested event,
    Emitter<GetCategoriesState> emit,
  ) async {
    final current = state;
    if (current is! GetCategoriesSuccess ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }

    final nextPage = _currentPage + 1;
    emit(
      GetCategoriesSuccess(
        categories: current.categories,
        count: current.count,
        hasMore: current.hasMore,
        isLoadingMore: true,
      ),
    );

    try {
      final response = await _fetch(page: nextPage);
      _currentPage = nextPage;
      _accumulated = [..._accumulated, ...response.results];
      _count = response.count;
      emit(_successState());
    } on ApiException catch (e) {
      emit(
        GetCategoriesSuccess(
          categories: current.categories,
          count: current.count,
          hasMore: current.hasMore,
          loadMoreError: e.message,
        ),
      );
    } catch (_) {
      emit(
        GetCategoriesSuccess(
          categories: current.categories,
          count: current.count,
          hasMore: current.hasMore,
          loadMoreError: 'تعذّر تحميل المزيد. حاول مرة أخرى.',
        ),
      );
    }
  }

  Future<CategoriesResponseEntity> _fetch({required int page}) {
    return getCategoriesUseCase(page: page, pageSize: _pageSize);
  }

  GetCategoriesSuccess _successState() {
    return GetCategoriesSuccess(
      categories: _accumulated,
      count: _count,
      hasMore: _accumulated.length < _count && _accumulated.isNotEmpty,
    );
  }

  void _onGetCategoriesReset(
    GetCategoriesReset event,
    Emitter<GetCategoriesState> emit,
  ) {
    _currentPage = 1;
    _accumulated = const [];
    _count = 0;
    emit(GetCategoriesInitial());
  }
}
