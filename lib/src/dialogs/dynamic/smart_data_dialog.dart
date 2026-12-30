import 'package:flutter/material.dart';

import '../../dynamic_data/builders/smart_data_builder.dart';
import '../../widgets/smart_action_bar.dart';
import '../general/smart_dialog_frame.dart';
import '../general/smart_dialog_widget.dart';

/// A dialog that opens at once and shows data of type [D] as it arrives, with
/// a result of type [R].
///
/// Close it from the content with `SmartPopup.close(context, result)`, or with
/// one of the [actions].
class SmartDataDialog<D, R extends Object?> extends SmartDialogWidget<R> {
  /// Loads the data with [fetch], once.
  const SmartDataDialog.future({
    super.key,
    this.title,
    this.actions = const [],
    this.scrollable = true,
    required Future<D> Function() this.fetch,
    this.initialData,
    required this.builder,
    this.builders = const SmartStateBuilders(),
  }) : stream = null,
       resubscribe = null,
       listenable = null,
       select = null;

  /// Follows [stream] until the dialog closes.
  const SmartDataDialog.stream({
    super.key,
    this.title,
    this.actions = const [],
    this.scrollable = true,
    required Stream<D> this.stream,
    this.resubscribe,
    this.initialData,
    required this.builder,
    this.builders = const SmartStateBuilders(),
  }) : fetch = null,
       listenable = null,
       select = null;

  /// Reads the data with [select] whenever [listenable] changes.
  const SmartDataDialog.listenable({
    super.key,
    this.title,
    this.actions = const [],
    this.scrollable = true,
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

  /// Whether the dialog makes the content scroll. Turn it off if the content
  /// is a scroll view.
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
  Widget build(BuildContext context) => SmartDialogFrame<R>(
    title: title,
    actions: actions,
    scrollable: scrollable,
    textAlign: TextAlign.start,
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
