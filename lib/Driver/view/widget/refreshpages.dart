import 'package:flutter/material.dart';

class RefreshableList extends StatelessWidget {
  final Future Function() onRefresh;
  final Future<dynamic> futureData;
  final Widget Function(BuildContext context, AsyncSnapshot<dynamic> snapshot)
      builder;

  const RefreshableList({
    Key? key,
    required this.onRefresh,
    required this.futureData,
    required this.builder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: FutureBuilder(
        future: futureData,
        builder: builder,
      ),
    );
  }
}
