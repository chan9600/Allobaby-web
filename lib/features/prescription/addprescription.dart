import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/user/medicine_api.dart';
import 'package:savemom/components/image_viewer.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/services/firebase.dart';
import 'package:savemom/utils/image_utils.dart';

class AddPrescription extends StatefulWidget {
  final Function onPrescriptionAdded;
  const AddPrescription({super.key, required this.onPrescriptionAdded});

  @override
  State<AddPrescription> createState() => _AddPrescriptionState();
}

class _AddPrescriptionState extends State<AddPrescription> {
  String? imageUrl;
  String? prescriptionType;
  String? userId;
  bool isLoading = false;

  final TextEditingController descriptionController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadUserId() async {
    final id = Userapi.getUserID()!;
    setState(() => userId = id);
  }

  Future<void> _addPrescription() async {
    if (!_formKey.currentState!.validate()) return;

    if (imageUrl == null) {
      showToast("Please add an image", false);
      return;
    }

    setState(() => isLoading = true);

    try {
      
      final prescriptionData = {
        "imageUrl": imageUrl,
        "description": descriptionController.text.trim(),
        "medicines": _parsedMedicines,
        "medicine_start_date": airesponse?["medicine_start_date"],
        "doctor_name": airesponse?["doctor_name"],

      };

      print(prescriptionData);

      final req = await MedicineApi.createPrescription(prescriptionData);

      if(req.success){
        widget.onPrescriptionAdded();
      Navigator.pop(context);

      }

      showToast(req.detail, req.success);
    } catch (e) {
      showToast("Failed to add prescription", false);
    } finally {
      setState(() => isLoading = false);
    }
  }



  List<dynamic> _parsedMedicines = [];

  Future<void> _showImagePicker() async {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height / 5,
        padding: const EdgeInsets.symmetric(vertical: 18.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
           Text(
              "Choose photo from:".tr,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            _ImagePickerButton(
              icon: 'assets/General/camera.png',
              color: Colors.amberAccent,
              tooltip: 'Camera',
              onPressed: () => _getImage(true),
            ),
            _ImagePickerButton(
              icon: 'assets/General/gallery.png',
              color: Colors.indigoAccent,
              tooltip: 'Gallery',
              onPressed: () => _getImage(false),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _getImage(bool fromCamera) async {

    if (fromCamera) {
      final imgUrl = await Imageutils.getImageFromCamera(context);
      if (imgUrl != null) {
        setState(() => imageUrl = imgUrl[0] as String);
        _askAI(imgUrl[1] as File);
      }
    } else {
      final imgs = await Imageutils.getImageFromGallery(context);
      if (imgs == null) return;
      setState(() => imageUrl = imgs[0] as String);
          _askAI(imgs[1] as File);
    }
  }

  bool isValid = false;

  dynamic airesponse;

  Future<void> _askAI(File imgs) async {

    String schema = """{
      is_valid_prescription: boolean, // true if prescription is valid
      "description": "string // generate summary of the prescription. speak user friendly",
      "doctor_name": "string",
      "medicine_start_date": "datetime give as yyyy-mm-dd",
      medicines: [
        {
          "name": "string",
          "timings": ["can be Mornnig, Afternoon, Evening, Night"],
          "notes": "string" //  give usage of the medicine
          "durationDays" : int
        }
      ],
    }""";

    String prompt = """This is a prescription . 
      parse it and return a json object with the following schema: $schema """;
    dynamic res = json.decode(await OurFirebase.askVertexAi(imgs, prompt));
    print(res);

    setState(() {
      _parsedMedicines = res?["medicines"] ?? [];
      descriptionController.text = res?["description"] ?? "";
      isValid = res?["is_valid_prescription"] ?? false;
      airesponse = res;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text("Add Prescription".tr),
        ),
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _ImagePreview(
                    imageUrl: imageUrl,
                    onTap: () {
                      
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: _showImagePicker,
                        icon: const Icon(Icons.add_a_photo),
                        label: Text("Upload Image".tr),
                      ),
                    ],
                  ),
                  // Uncomment if you want to use prescription type selection
                  // searchBox(
                  //   "Select Type of Prescription",
                  //   prescriptionTypes,
                  //   (value) => setState(() => prescriptionType = value),
                  // ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: descriptionController,
                    decoration: InputDecoration(
                      labelText: "Write Description".tr,
                      border: const OutlineInputBorder(),
                    ),
                    maxLines: 5,
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter description'.tr;
                      }
                      return null;
                    },
                  ),
      
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Medicines".tr,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final medicine = await showDialog<Map<String, dynamic>>(
                              context: context,
                              builder: (context) {
                                final nameController = TextEditingController();
                                final notesController = TextEditingController();
                                final timings = <String, bool>{
                                  "Morning": false,
                                  "Afternoon": false,
                                  "Evening": false,
                                  "Night": false,
                                };
                                return AlertDialog(
                                  title: Text("Add Medicine".tr),
                                  content: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        TextField(
                                          controller: nameController,
                                          decoration:  InputDecoration(labelText: "Name".tr),
                                        ),
                                        const SizedBox(height: 10),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text("Timings".tr, style: TextStyle(fontWeight: FontWeight.w600)),
                                        ),
                                        ...timings.keys.map((t) => StatefulBuilder(
                                          builder: (context, setStateSB) => CheckboxListTile(
                                            title: Text(t.tr),
                                            value: timings[t],
                                            onChanged: (val) {
                                              setStateSB(() {
                                                timings[t] = val ?? false;
                                              });
                                            },
                                            dense: true,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                        )),
                                        TextField(
                                          controller: notesController,
                                          decoration: InputDecoration(labelText: "Notes".tr),
                                        ),
                                      ],
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child:  Text("Cancel".tr),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        if (nameController.text.trim().isEmpty) return;
                                        Navigator.pop(context, {
                                          "name": nameController.text.trim(),
                                          "timings": timings.entries.where((e) => e.value).map((e) => e.key).toList(),
                                          "notes": notesController.text.trim(),
                                        });
                                      },
                                      child: Text("Add".tr),
                                    ),
                                  ],
                                );
                              },
                            );
                            if (medicine != null) {
                              setState(() {
                                _parsedMedicines ??= [];
                                _parsedMedicines.add(medicine);
                              });
                            }
                          },
                          icon: const Icon(Icons.add),
                          label:  Text("Add Manually".tr),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  if ((_parsedMedicines).isNotEmpty)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _parsedMedicines.length,
                      itemBuilder: (context, idx) {
                        final med = _parsedMedicines[idx];
                          return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            title: Text(med['name'] ?? ''),
                            subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (med['timings'] != null && med['timings'] is List && (med['timings'] as List).isNotEmpty)
                              Text("Timings: ${(med['timings'] as List).join(', ')}".tr),
                              if (med['notes'] != null && (med['notes'] as String).isNotEmpty)
                              Text("Notes: ${med['notes']}".tr),
                            ],
                            ),
                            trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() {
                              (_parsedMedicines).removeAt(idx);
                              });
                            },
                            ),
                            onTap: () async {
                            final nameController = TextEditingController(text: med['name'] ?? '');
                            final notesController = TextEditingController(text: med['notes'] ?? '');
                            final timings = <String, bool>{
                              "Morning": (med['timings'] ?? []).contains("Morning"),
                              "Afternoon": (med['timings'] ?? []).contains("Afternoon"),
                              "Evening": (med['timings'] ?? []).contains("Evening"),
                              "Night": (med['timings'] ?? []).contains("Night"),
                            };
                            final editedMedicine = await showDialog<Map<String, dynamic>>(
                              context: context,
                              builder: (context) {
                              return AlertDialog(
                                title:  Text("Edit Medicine".tr),
                                content: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                  TextField(
                                    controller: nameController,
                                    decoration:  InputDecoration(labelText: "Name".tr),
                                  ),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text("Timings".tr, style: TextStyle(fontWeight: FontWeight.w600)),
                                  ),
                                  ...timings.keys.map((t) => StatefulBuilder(
                                    builder: (context, setStateSB) => CheckboxListTile(
                                    title: Text(t.tr),
                                    value: timings[t],
                                    onChanged: (val) {
                                      setStateSB(() {
                                      timings[t] = val ?? false;
                                      });
                                    },
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    ),
                                  )),
                                  TextField(
                                    controller: notesController,
                                    decoration: InputDecoration(labelText: "Notes".tr),
                                  ),
                                  ],
                                ),
                                ),
                                actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text("Cancel".tr),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                  if (nameController.text.trim().isEmpty) return;
                                  Navigator.pop(context, {
                                    "name": nameController.text.trim(),
                                    "timings": timings.entries.where((e) => e.value).map((e) => e.key).toList(),
                                    "notes": notesController.text.trim(),
                                  });
                                  },
                                  child: Text("Save".tr),
                                ),
                                ],
                              );
                              },
                            );
                            if (editedMedicine != null) {
                              setState(() {
                              _parsedMedicines[idx] = editedMedicine;
                              });
                            }
                            },
                          ),
                          );
                      
                      },
                    )
                  else
                     Text("No medicines parsed yet.".tr),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: 300,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _addPrescription,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator()
                          : Text("ADD PRESCRIPTION".tr),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ImagePickerButton extends StatelessWidget {
  final String icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  const _ImagePickerButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      elevation: 0,
      tooltip: tooltip,
      onPressed: onPressed,
      backgroundColor: color,
      child: Image.asset(
        icon,
        scale: 16,
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final String? imageUrl;
  final VoidCallback onTap;

  const _ImagePreview({
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (imageUrl != null) {
          showImage(context, imageUrl!);
        }
      },
      child: Container(
        height: MediaQuery.of(context).size.height / 3,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(4),
        ),
        child: imageUrl == null
            ? Center(
                child: Text(
                  "Click to View Image".tr,
                  style: const TextStyle(fontSize: 18),
                ),
              )
            : CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                errorWidget: (context, error, stackTrace) => Center(
                  child: Text("Error loading image".tr),
                ),
              ),
      ),
    );
  }
}
