import 'package:flutter/material.dart';

import '../../dynamic_data/builders/smart_data_builder.dart';
import '../../widgets/smart_action_bar.dart';
import '../general/smart_sheet_frame.dart';
import '../general/smart_sheet_widget.dart';

/// A sheet that opens at once and shows data of type [D] as it arrives, with
/// a result of type [R].
///
/// Close it from the content with `SmartPopup.close(context, result)`, or with
/// one of the [actions].
class SmartDataSheet<D, R extends Object?> extends SmartSheetWidget<R> {
  /// Loads the data with [fetch], once.
  const SmartDataSheet.future({
    super.key,
    this.title,
    this.actions = const [],
    this.scrollable = false,
    required Future<D> Function() this.fetch,
    this.initialData,
    required this.builder,
    this.builders = const SmartStateBuilders(),
  }) : stream = null,
       resubscribe = null,
       listenable = null,
       select = null;

  /// Follows [stream] until the sheet closes.
  const SmartDataSheet.stream({
    super.key,
    this.title,
    this.actions = const [],
    this.scrollable = false,
    required Stream<D> this.stream,
    this.resubscribe,
    this.initialData,
    required this.builder,
    this.builders = const SmartStateBuilders(),
  }) : fetch = null,
       listenable = null,
       select = null;

  /// Reads the data with [select] whenever [listenable] changes.
  const SmartDataSheet.listenable({
    super.key,
    this.title,
    this.actions = const [],
    this.scrollable = false,
    required Listenable this.listenable,
    required D Function() this.select,
    required this.builder,
    this.builders = const SmartStateBuilders(),
  }) : fetch = null,
       stream = null,
       resubscribe = null,
       initialData = null;

  /// Title.
  final String? title;

  /// Buttons, with the main one last.
  final List<SmartPopupAction<R>> actions;

  /// Whether the sheet makes the content scroll. Turn it on for
  /// content that is not a scroll view but may be taller than the screen.
  final bool scrollable;

  /// Loads the data.
  final Future<D> Function()? fetch;

  /// Delivers the data.
  final Stream<D>? stream;

  /// Creates a new stream when trying again after an error.
  final Stream<D> Function()? resubscribe;

  /// Tells when the data changed.
  final Listenable? listenable;

  /// Reads the data from [listenable].
  final D Function()? select;

  /// Data to show until the first answer.
  final D? initialData;

  /// Builds the content.
  final SmartContentBuilder<D> builder;

  /// Builds the loading, empty, error and other states.
  final SmartStateBuilders<D> builders;

  @override
  Widget build(BuildContext context) => SmartSheetFrame<R>(
    title: title,
    actions: actions,
    scrollable: scrollable,
    child: fetch != null
        ? SmartAsyncView<D>.future(
            fetch: fetch!,
            initialData: initialData,
            builder: builder,
            builders: builders,
          )
        : stream != null
        ? SmartAsyncView<D>.stream(
            stream: stream!,
            resubscribe: resubscribe,
            initialData: initialData,
            builder: builder,
            builders: builders,
          )
        : SmartAsyncView<D>.listenable(
            listenable: listenable!,
            select: select!,
            builder: builder,
            builders: builders,
          ),
  );
}
