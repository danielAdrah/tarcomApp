part of 'get_categories_bloc.dart';

sealed class GetCategoriesEvent extends Equatable {
  const GetCategoriesEvent();

  @override
  List<Object> get props => [];
}

/// جلب الفئات لأول مرة أو إعادة المحاولة بعد الفشل.
class GetCategoriesRequested extends GetCategoriesEvent {
  const GetCategoriesRequested({this.pageSize});

  final int? pageSize;

  @override
  List<Object> get props => [?pageSize];
}

/// إعادة جلب الفئات، مثلاً عند السحب للتحديث.
class GetCategoriesRefreshRequested extends GetCategoriesEvent {
  const GetCategoriesRefreshRequested();
}

/// Fetch the next page of categories and append it to the current results.
class GetCategoriesLoadMoreRequested extends GetCategoriesEvent {
  const GetCategoriesLoadMoreRequested();
}

/// إعادة الحالة إلى Initial.
class GetCategoriesReset extends GetCategoriesEvent {
  const GetCategoriesReset();
}
