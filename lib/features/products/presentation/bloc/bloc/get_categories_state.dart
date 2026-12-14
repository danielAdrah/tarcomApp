part of 'get_categories_bloc.dart';

sealed class GetCategoriesState extends Equatable {
  const GetCategoriesState();

  @override
  List<Object> get props => [];
}

final class GetCategoriesInitial extends GetCategoriesState {}

/// أثناء تحميل الفئات.
class GetCategoriesLoading extends GetCategoriesState {
  const GetCategoriesLoading();
}

/// تم جلب الفئات بنجاح.
class GetCategoriesSuccess extends GetCategoriesState {
  final List<CategoryEntity> categories;
  final int count;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;

  const GetCategoriesSuccess({
    required this.categories,
    required this.count,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  @override
  List<Object> get props => [
    categories,
    count,
    hasMore,
    isLoadingMore,
    ?loadMoreError,
  ];
}

/// فشل طلب جلب الفئات.
class GetCategoriesFailure extends GetCategoriesState {
  final String message;
  final ApiException? exception;

  const GetCategoriesFailure({required this.message, this.exception});

  @override
  List<Object> get props => [message, ?exception];
}
