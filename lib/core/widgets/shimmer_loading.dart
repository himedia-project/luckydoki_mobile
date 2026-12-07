import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({
    this.width,
    required this.height,
    this.radius = 12,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF262626) : const Color(0xFFEDEDED),
      highlightColor:
          isDark ? const Color(0xFF383838) : const Color(0xFFFAFAFA),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class BannerShimmer extends StatelessWidget {
  const BannerShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: _ShimmerBox(height: 190, radius: 16),
    );
  }
}

class HorizontalProductShimmer extends StatelessWidget {
  const HorizontalProductShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 245,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, _) => const SizedBox(
          width: 152,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ShimmerBox(width: 152, height: 152, radius: 12),
              SizedBox(height: 8),
              _ShimmerBox(width: 90, height: 12, radius: 6),
              SizedBox(height: 6),
              _ShimmerBox(width: 140, height: 14, radius: 6),
              SizedBox(height: 6),
              _ShimmerBox(width: 80, height: 16, radius: 6),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductGridShimmer extends StatelessWidget {
  const ProductGridShimmer({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 12,
        childAspectRatio: 0.64,
      ),
      itemCount: itemCount,
      itemBuilder: (_, _) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(aspectRatio: 1, child: _ShimmerBox(height: 160)),
          SizedBox(height: 8),
          _ShimmerBox(width: 70, height: 12, radius: 6),
          SizedBox(height: 6),
          _ShimmerBox(height: 14, radius: 6),
          SizedBox(height: 6),
          _ShimmerBox(width: 90, height: 16, radius: 6),
        ],
      ),
    );
  }
}

class CommunityListShimmer extends StatelessWidget {
  const CommunityListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (_, _) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ShimmerBox(width: 36, height: 36, radius: 18),
              SizedBox(width: 10),
              _ShimmerBox(width: 110, height: 14, radius: 6),
            ],
          ),
          SizedBox(height: 10),
          _ShimmerBox(height: 180, radius: 14),
          SizedBox(height: 10),
          _ShimmerBox(width: 220, height: 16, radius: 6),
        ],
      ),
    );
  }
}
