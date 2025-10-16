import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showImage(BuildContext context, String image) {
  showDialog(
    context: context,
    builder: (context) => Container(
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      color: Colors.black,
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            InteractiveViewer(
              child: Center(
                  child: image == null
                      ? Text(
                          "NO IMAGE".tr,
                          style: const TextStyle(
                              fontSize: 18, color: Colors.white),
                        )
                      : CachedNetworkImage(
                          imageUrl: image,
                          progressIndicatorBuilder: (context, url, progress) =>
                              Center(
                            child: CircularProgressIndicator(
                              value: progress.progress,
                            ),
                          ),
                        )),
            ),
            Padding(
              padding: EdgeInsets.all(10),
              child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context)),
            ),
          ],
        ),
      ),
    ),
  );
}
