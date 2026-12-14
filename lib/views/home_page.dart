import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_curve_visualizer/model/curve_model.dart';
import 'package:flutter_curve_visualizer/views/widgets/graph/graph_settings_provider.dart';
import 'package:flutter_curve_visualizer/views/widgets/graph/graph_settings.dart';
import 'package:flutter_curve_visualizer/views/widgets/screen_mode.dart';
import 'package:flutter_curve_visualizer/views/widgets/appbar.dart';
import 'package:flutter_curve_visualizer/views/widgets/dropdown_menu.dart';
import 'package:flutter_curve_visualizer/views/widgets/graph/graph_widget.dart';
import 'package:flutter_curve_visualizer/views/widgets/switch.dart';
import 'package:flutter_curve_visualizer/views/widgets/time_slider.dart';
import 'package:provider/provider.dart';
import 'widgets/animated_box/animated_boxes.dart';
import 'widgets/animated_box/provider.dart';
import 'widgets/code_block.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController playPauseController;
  late AnimationController controller;
  late CurvedAnimation curveAnimation;

  late GraphSettings settings;
  late GraphSettingsProvider settingsProvider;

  @override
  void initState() {
    super.initState();

    settingsProvider = context.read<GraphSettingsProvider>();

    settings = settingsProvider.load();

    playPauseController = AnimationController(
      vsync: this,
      duration: 100.ms,
      reverseDuration: 100.ms,
    )..forward();

    controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: settings.animationTime),
    )..repeat(reverse: true);

    curveAnimation = CurvedAnimation(
      parent: controller,
      curve: settings.selectedCurve.curve,
    );
  }

  @override
  void dispose() {
    playPauseController.dispose();
    controller.dispose();
    super.dispose();
  }

  void updateCategory(String? category) {
    if (category == null) return;

    setState(() {
      settings = settings.copyWith(
        selectedCategory: category,
        selectedCurve: CurveModel.list[category]!.first,
      );
      curveAnimation.curve = settings.selectedCurve.curve;
    });

    settingsProvider.save(settings);
  }

  void updateCurve(CurveModel? curve) {
    if (curve == null || curve == settings.selectedCurve) return;

    setState(() {
      settings = settings.copyWith(selectedCurve: curve);
      curveAnimation.curve = curve.curve;
    });

    settingsProvider.save(settings);
  }

  void updateAnimationTime(double seconds) {
    // return if both values are same
    if (settings.animationTime == seconds.toInt()) return;

    setState(() {
      settings = settings.copyWith(animationTime: seconds.toInt());

      controller.duration = Duration(seconds: settings.animationTime);

      curveAnimation.curve = settings.selectedCurve.curve;

      if (controller.isForwardOrCompleted) {
        controller.repeat(reverse: true);
      } else {
        controller.reverse().then((value) => controller.repeat(reverse: true));
      }

      playPauseController.forward();
    });

    settingsProvider.save(settings);
  }

  void playPauseAnimation() {
    if (controller.isAnimating) {
      controller.stop();
      playPauseController.reverse();
    } else {
      if (controller.isForwardOrCompleted) {
        controller.repeat(reverse: true);
      } else {
        controller.reverse().then((value) => controller.repeat(reverse: true));
      }
      playPauseController.forward();
    }
  }

  void enableAxisLine(bool value) {
    setState(() {
      settings = settings.copyWith(enableAxisLines: value);
    });
    settingsProvider.save(settings);
  }

  void enableCurveOutLine(bool value) {
    setState(() {
      settings = settings.copyWith(enableCurveOutline: value);
    });
    settingsProvider.save(settings);
  }

  @override
  Widget build(BuildContext context) {
    final screenMode = ScreenModeWidget.of(context);

    final double spacing = screenMode.spacing;

    final animationWidget = Column(
      spacing: spacing,
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Graph
        GraphWidget(
          controller: controller,
          animation: curveAnimation,
          settings: settings,
        ),

        // Box Animations
        Consumer<AnimatedBoxesProvider>(
          builder: (context, value, child) {
            final list = value.animationBoxReordableList;

            return AnimationBoxes(
              curveAnimation: curveAnimation,
              animationTypes: list,
              onAcceptWithDetails: (details, item) {
                final oldIndex = list.indexOf(details.data);
                final newIndex = list.indexOf(item);

                if (oldIndex != -1 && newIndex != -1) {
                  list.removeAt(oldIndex);
                  list.insert(newIndex, details.data);
                  value.saveList(list);
                }
              },
            );
          },
        ),
        SizedBox(height: spacing * 2),
      ],
    );

    final controlsWidget = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: spacing,
        children: [
          CodeBlock(code: settings.selectedCurve.code),

          // Curve selector
          Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              // Curve category
              DropdownMenuWidget<String>(
                title: "Category",
                value: settings.selectedCategory,
                items: CurveModel.list.keys.toList(),
                onChanged: updateCategory,
              ),

              // Curve type
              DropdownMenuWidget<CurveModel>(
                title: "Curve",
                value: settings.selectedCurve,
                items: CurveModel.list[settings.selectedCategory]!.toList(),
                onChanged: updateCurve,
                builder: (context, value, textStyle) {
                  return Text(value.name.toString(), style: textStyle);
                },
              ),
            ],
          ),

          // Animation time
          TimeSlider(
            animationTime: settings.animationTime,
            onChanged: updateAnimationTime,
          ),

          // Disable/Enable Axis
          CustomSwitch(
            title: "Axis Lines",
            subtitle: "allow axis lines on the graph",
            value: settings.enableAxisLines,
            onChanged: enableAxisLine,
          ),

          // Disable/Enable Curve Outline
          CustomSwitch(
            title: "Curve Outline",
            subtitle: "allow outline of the curve",
            value: settings.enableCurveOutline,
            onChanged: enableCurveOutLine,
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: HomeAppBar(),
      drawer: screenMode.isMobileOrTablet
          ? Drawer(
              width: MediaQuery.sizeOf(context).width * .50,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 32, 8, 8),
                child: Align(alignment: .topCenter, child: controlsWidget),
              ),
            )
          : null,
      floatingActionButton: FloatingActionButton(
        onPressed: playPauseAnimation,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: AnimatedIcon(
            icon: AnimatedIcons.play_pause,
            progress: playPauseController,
          ),
        ),
      ),
      body: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        width: double.infinity,
        child: SingleChildScrollView(
          child: switch (ScreenModeWidget.of(context)) {
            ScreenMode.mobile => animationWidget,
            ScreenMode.tablet => animationWidget,
            ScreenMode.web => Row(
              spacing: spacing,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(flex: 2, child: animationWidget),
                Flexible(flex: 1, child: controlsWidget),
                SizedBox(width: spacing * 3),
              ],
            ),
          },
        ),
      ),
    );
  }
}
