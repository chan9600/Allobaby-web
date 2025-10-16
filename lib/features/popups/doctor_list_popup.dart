import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/user/doctor_api.dart';
import 'package:savemom/model/entity.dart';

class DoctorListPopup extends StatefulWidget {
  final Entity? selectedHospital;
  final Entity? selectedDoctor;
  final Function(Entity?) onSelect;
  final bool open;

  const DoctorListPopup({
    super.key,
    required this.onSelect,
    required this.selectedDoctor,
    required this.selectedHospital,
    this.open = false,
  });

  @override
  State<DoctorListPopup> createState() => _DoctorSelectionModalState();
}

class _DoctorSelectionModalState extends State<DoctorListPopup> {
  List<Entity> _doctors = [];
  List<Entity> _filteredDoctors = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDoctors(null);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
      _loadDoctors(_searchQuery);
    });
  }



  Future<void> _loadDoctors(search) async {

    if (widget.selectedHospital == null) {
      setState(() {
        _isLoading = false;
        _doctors = [];
        _filteredDoctors = [];
      });
      return;
    }

    if (widget.selectedHospital == null) {
      setState(() {
        _isLoading = false;
        _doctors = [];
        _filteredDoctors = [];
      });
      return;
    }

    try {
      final req = await DoctorApi.getDoctorsPaginated(widget.selectedHospital!.id,1,search);
      
      if (req.success) {
        final doctors = Entity.fromJsonArray(req.items);
        setState(() {
          _doctors = doctors;
          _filteredDoctors = List.from(doctors);
          _isLoading = false;
        });
      } else {
        setState(() {
          _doctors = [];
          _filteredDoctors = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _doctors = [];
        _filteredDoctors = [];
        _isLoading = false;
      });
    }
  }

  void _selectDoctor(Entity doctor) {
    widget.onSelect(doctor);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "Select Doctor".tr,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),

          // Search Box
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                hintText: "Search doctor...".tr,
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primaryColor, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),

          // Doctor List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredDoctors.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.person_search,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isEmpty 
                                  ? "No doctors available".tr
                                  : "No doctors found".tr,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _filteredDoctors.length,
                        itemBuilder: (context, index) {
                          final doctor = _filteredDoctors[index];
                          final isSelected = widget.selectedDoctor?.name == doctor.name;

                          return ListTile(
                            onTap: () => _selectDoctor(doctor),
                            title: Text(
                              doctor.name.tr,
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? primaryColor : null,
                              ),
                            ),
                            selected: isSelected,
                            selectedTileColor: primaryColor.withOpacity(0.1),
                            leading: CircleAvatar(
                              child: renderUserImage(doctor.image, null),
                            ),
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_circle,
                                    color: primaryColor,
                                  )
                                : null,
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
