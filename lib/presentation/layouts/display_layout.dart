import 'dart:core';
import '../screens/details_screen.dart';
import '../../utils/navigation_utils.dart';
import '../../data/models/data_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:men/constants/app_sizes.dart';
import '../../constants/app_text_styles.dart';
import 'package:men/constants/app_colors.dart';
import '../screens/display_screen/widgets/chart_widgets.dart';
import '../screens/display_screen/painters/line_painter.dart';
import 'package:men/constants/numbers/calculation_constants.dart';
import '../screens/display_screen/widgets/animation_managers.dart';
import '../screens/display_screen/painters/donut_chart_painter.dart';


class DisplayLayout extends StatefulWidget {
  final List<ItemModel> dataHeirs;

  const DisplayLayout({
    required this.dataHeirs,
    super.key,
  });

  @override
  State<DisplayLayout> createState() => _DisplayLayoutState();
}


class _DisplayLayoutState extends State<DisplayLayout>
    with TickerProviderStateMixin {

  DisplayAnimationManager? _animationManager;

  static const _spacingSize = 300.0;

  @override
  void initState() {
    super.initState();
    _initManager(widget.dataHeirs);
  }

  @override
  void didUpdateWidget(covariant DisplayLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_sameData(oldWidget.dataHeirs, widget.dataHeirs)) {
      _initManager(widget.dataHeirs);
    }
  }

  bool _sameData(List<ItemModel> a, List<ItemModel> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _initManager(List<ItemModel> heirs) {
    if (heirs.isEmpty) return;

    _animationManager?.dispose();

    final manager = DisplayAnimationManager(
      vsync: this,
      heirsData: heirs,
    );

    // ربط تحديثات الأنيميشن بإعادة بناء الـ Layout
    manager.onUpdate = () {
      if (mounted) setState(() {});
    };

    manager.initializeAnimations();

    _animationManager = manager;
  }

  @override
  void dispose() {
    _animationManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final manager = _animationManager;

    if (manager == null) {
      return const Scaffold(
        backgroundColor: AppColors.darkGrey,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.darkGrey,
        appBar: _buildDisplayAppBar(context),
        body: _buildDisplayBody(context, widget.dataHeirs, manager),
      ),
    );
  }


  AppBar _buildDisplayAppBar(BuildContext context) {
    return AppBar(
      scrolledUnderElevation: CalculationConstants.zero,
      title: const Text(
        'النتيجة',
        style: AppTextStyles.textStyle,
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.white),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
      backgroundColor: AppColors.darkGrey,
    );
  }


  Widget _buildDisplayBody(
      BuildContext context,
      List<ItemModel> dataHeirs,
      DisplayAnimationManager animationManager,
      ) {
    return Column(
      children: [
        Center(
          child: Container(
            width: _spacingSize,
            height: _spacingSize,
            child: CustomPaint(
              painter: DonutChartPainter(
                  dataset: dataHeirs,
                  fullAngle: animationManager.fullAngle
              ),
            ),
          ),
        ),
        Expanded(
          child: Container(
            child: ListView.builder(
              scrollDirection: Axis.vertical,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(
                  top: CalculationConstants.twenty,
                  bottom: CalculationConstants.twenty),
              itemCount: dataHeirs.length,
              itemBuilder: (context, index) {
                return ChartLabelWidget(
                  label: dataHeirs[index].title,
                  anime: animationManager.animation.value,
                  value: animationManager.degrees[index],
                  isActive: animationManager.showLines[index],
                  color: dataHeirs[index].color,
                  linePainter: LinePainter(
                      animationManager.animations[index],
                      dataHeirs[index].color,
                      animationManager.showLines[index]
                  ),
                  animation: animationManager.animations[index],
                );
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: MaterialButton(
            height: 50.0,
            onPressed: () {
              NavigationUtils.build(context, DetailsScreen());
            },
            child: const Text(
              "التفاصيل",
              style: TextStyle(
                fontSize: AppSizes.fontSize25,
                fontWeight: FontWeight.bold,
              ),
            ),
            color: AppColors.amber,
          ),
        ),
      ],
    );
  }
}