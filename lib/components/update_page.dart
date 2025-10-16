import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdatePage extends StatelessWidget {
	
	const UpdatePage({Key? key}) : super(key: key);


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
		return Scaffold(
			backgroundColor: Colors.white,
			body: SafeArea(
				child: Center(
					child: Padding(
						padding: const EdgeInsets.symmetric(horizontal: 32.0),
						child: Column(
							mainAxisAlignment: MainAxisAlignment.center,
							crossAxisAlignment: CrossAxisAlignment.center,
							children: [
				       Icon(Icons.system_update,
					       size: 100, color: Theme.of(context).primaryColor),
								const SizedBox(height: 32),
								 Text(
									'Update Required'.tr,
									style: TextStyle(
										fontSize: 28,
										fontWeight: FontWeight.bold,
										color: Colors.black87,
									),
									textAlign: TextAlign.center,
								),
								const SizedBox(height: 16),
								 Text(
									'This version of the app is out of date.\nPlease update to continue using all features.'.tr,
									style: TextStyle(
										fontSize: 18,
										color: Colors.black54,
									),
									textAlign: TextAlign.center,
								),
								const SizedBox(height: 40),
				       SizedBox(
					       width: double.infinity,
					       child: ElevatedButton.icon(
						       icon: const Icon(Icons.open_in_new),
						       style: ElevatedButton.styleFrom(
							       backgroundColor: Theme.of(context).primaryColor,
							       foregroundColor: Colors.white,
							       padding: const EdgeInsets.symmetric(vertical: 16),
							       textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
							       shape: RoundedRectangleBorder(
								       borderRadius: BorderRadius.circular(12),
							       ),
						       ),
						       onPressed: () => _launchURL(context),
						       label:  Text('Update Now'.tr),
					       ),
				       ),
								const SizedBox(height: 24),
								TextButton(
									onPressed: () => _launchURL(context),
									child:  Text('Get the latest version from the Play Store'.tr),
								),
							],
						),
					),
				),
			),
		);
	}
}
