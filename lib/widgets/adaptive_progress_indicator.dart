import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lingafriq/utils/utils.dart';

class AdaptiveProgressIndicator extends StatelessWidget {
  final String? message;
  const AdaptiveProgressIndicator({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
        child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (!kIsWeb && Platform.isIOS)
          const CupertinoActivityIndicator()
        else
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
          ),
        const SizedBox(height: 16),
        Text(
          message ?? 'Please Wait',
          style: TextStyle(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.60),
            fontSize: 16.sp,
          ),
        ),
      ],
    ));
  }
}
