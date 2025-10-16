import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateRequiredDialog extends StatelessWidget {
	
	const UpdateRequiredDialog({Key? key}) : super(key: key);


  final String updateUrl = "https://play.google.com/store/apps/details?id=com.savemom.allobaby&hl=en";

	void _launchURL(BuildContext context) async {
		final uri = Uri.parse(updateUrl);
		if (await canLaunchUrl(uri)) {
			await launchUrl(uri, mode: LaunchMode.externalApplication);
		} else {
			ScaffoldMessenger.of(context).showSnackBar(
				 SnackBar(content: Text('Could not open the update link.'.tr)),
			);
		}
	}

	@override
	Widget build(BuildContext context) {
		return AlertDialog(
			title: Text('App Out of Date'.tr),
			content:  Text('This version of the app is out of date. Please update to continue.'.tr),
			actions: [
				TextButton(
					onPressed: () => _launchURL(context),
					child:  Text('Update Now'.tr),
				),
			],
		);
	}
}
