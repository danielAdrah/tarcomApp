import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/common/custom_indecator.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/routes/nav_paths.dart';
import '../../domain/entities/category_entity.dart';

import '../bloc/bloc/get_categories_bloc.dart';
import '../widgets/category_cell.dart';
import '../widgets/category_shimmer_cell.dart';

class ProductsCategoryPage extends StatelessWidget {
  const ProductsCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<GetCategoriesBloc>()..add(const GetCategoriesRequested()),
      child: const _ProductsCategoryView(),
    );
  }
}

class _ProductsCategoryView extends StatefulWidget {
  const _ProductsCategoryView();

  @override
  State<_ProductsCategoryView> createState() => _ProductsCategoryViewState();
}

class _ProductsCategoryViewState extends State<_ProductsCategoryView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.maxScrollExtent - position.pixels <= 240.h) {
      context.read<GetCategoriesBloc>().add(
        const GetCategoriesLoadMoreRequested(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FadeInUp(
          delay: const Duration(milliseconds: 300),
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Banner
              SliverAppBar(
                automaticallyImplyLeading: false,
                stretch: true,
                expandedHeight: 200.h,
                backgroundColor: Colors.transparent,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: ZoomIn(
                    delay: const Duration(milliseconds: 350),
                    child: Image.asset(
                      'assets/img/products_banner.webp',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

              // Categories: Loading / Success / Failure
              BlocBuilder<GetCategoriesBloc, GetCategoriesState>(
                builder: (context, state) {
                  if (state is GetCategoriesInitial ||
                      state is GetCategoriesLoading) {
                    return _buildLoadingGrid();
                  }

                  if (state is GetCategoriesFailure) {
                    return _buildFailure(context, state.message);
                  }

                  if (state is GetCategoriesSuccess) {
                    final categories = state.categories;

                    if (categories.isEmpty) {
                      return _buildEmptyState();
                    }

                    return _buildCategoriesGrid(categories);
                  }

                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                },
              ),
              BlocBuilder<GetCategoriesBloc, GetCategoriesState>(
                builder: (context, state) {
                  if (state is GetCategoriesSuccess) {
                    return _buildFooter(context, state);
                  }
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingGrid() {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 15.r, vertical: 20.r),
      sliver: SliverGrid.builder(
        itemCount: 6,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 15.h,
          crossAxisSpacing: 15.w,
          childAspectRatio: 1,
        ),
        itemBuilder: (_, _) => const CategoryShimmerCell(),
      ),
    );
  }

  Widget _buildCategoriesGrid(List<CategoryEntity> categories) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 15.r, vertical: 20.r),
      sliver: SliverGrid.builder(
        itemCount: categories.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 15.h,
          crossAxisSpacing: 15.w,
          childAspectRatio: 1,
        ),
        itemBuilder: (context, index) {
          final category = categories[index];

          return CategoryCell(
            category: category,
            onTap: () {
              context.push(
                NavPaths.withinBranch(context, NavPaths.companies),
                extra: category,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFooter(BuildContext context, GetCategoriesSuccess state) {
    if (state.isLoadingMore) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: const Center(child: CustomIndecator(size: 26)),
        ),
      );
    }

    if (state.loadMoreError != null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          child: Column(
            children: [
              Text(
                state.loadMoreError!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              TextButton.icon(
                onPressed: () {
                  context.read<GetCategoriesBloc>().add(
                    const GetCategoriesLoadMoreRequested(),
                  );
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    if (!state.hasMore) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Center(
            child: Text(
              'نهاية القائمة',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ),
      );
    }

    return const SliverToBoxAdapter(child: SizedBox.shrink());
  }

  Widget _buildFailure(BuildContext context, String message) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 52.w,
                color: Theme.of(context).colorScheme.error,
              ),
              SizedBox(height: 16.h),
              Text(
                'تعذّر تحميل الفئات',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 8.h),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              SizedBox(height: 20.h),
              FilledButton.icon(
                onPressed: () {
                  context.read<GetCategoriesBloc>().add(
                    const GetCategoriesRequested(),
                  );
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.category_outlined,
                size: 100.w,
                color: AppColors.primary,
              ),
              SizedBox(height: 16.h),
              Text(
                'لا توجد فئات متاحة حالياً',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19.sp),
                // style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
