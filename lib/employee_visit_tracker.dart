import 'dart:convert';
import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:test_1/service/employee_service.dart';

import 'login_screen.dart';
import 'models/employee.dart';

class VisitListScreen extends StatefulWidget {
  const VisitListScreen({super.key});

  @override
  State<VisitListScreen> createState() => _VisitListScreenState();
}

class _VisitListScreenState extends State<VisitListScreen> {
  List<Visit> visits = [];

  List<Visit> filteredVisits = [];

  bool isLoading = true;

  String errorMessage = '';

  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    loadVisits();

    searchController.addListener(
      searchVisits,
    );
  }

  Future<void> loadVisits() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final data = await ApiService.getVisits();

      setState(() {
        visits = data;
        filteredVisits = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  void searchVisits() {
    final query = searchController.text.toLowerCase();

    setState(() {
      filteredVisits = visits.where((visit) {
        return visit.name.toLowerCase().contains(query) ||
            visit.phone.toLowerCase().contains(query) ||
            visit.status.toLowerCase().contains(query);
      }).toList();
    });
  }

  Future<void> deleteVisit(
    Visit visit,
  ) async {
    try {
      await ApiService.deleteVisit(
        visit.id!,
      );

      setState(() {
        visits.removeWhere(
          (item) => item.id == visit.id,
        );

        filteredVisits.removeWhere(
          (item) => item.id == visit.id,
        );
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Visit deleted successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Delete failed: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void confirmDelete(
    Visit visit,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Delete Visit',
          ),
          content: Text(
            'Are you sure you want to delete the visit for ${visit.name}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.pop(context);

                await deleteVisit(
                  visit,
                );
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Future<void> openVisitForm({
    Visit? visit,
  }) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VisitFormScreen(
          visit: visit,
        ),
      ),
    );

    if (result == true) {
      loadVisits();
    }
  }

  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  Widget statusChip(
    String status,
  ) {
    final completed = status.toLowerCase() == 'completed';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: completed
            ? Colors.green.withOpacity(0.12)
            : Colors.orange.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: completed ? Colors.green : Colors.orange,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget visitCard(
    Visit visit,
  ) {
    return Card(
      margin: const EdgeInsets.only(
        bottom: 14,
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  child: Text(
                    visit.name.isNotEmpty ? visit.name[0].toUpperCase() : '?',
                  ),
                ),
                const SizedBox(
                  width: 12,
                ),
                Expanded(
                  child: Text(
                    visit.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                statusChip(
                  visit.status,
                ),
              ],
            ),
            const SizedBox(
              height: 14,
            ),
            Row(
              children: [
                const Icon(
                  Icons.phone,
                  size: 19,
                  color: Colors.grey,
                ),
                const SizedBox(
                  width: 8,
                ),
                Text(
                  visit.phone,
                ),
              ],
            ),
            const SizedBox(
              height: 8,
            ),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 19,
                  color: Colors.grey,
                ),
                const SizedBox(
                  width: 8,
                ),
                Text(
                  visit.visitDate,
                ),
              ],
            ),
            const SizedBox(
              height: 8,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.location_on,
                  size: 20,
                  color: Colors.red,
                ),
                const SizedBox(
                  width: 8,
                ),
                Expanded(
                  child: Text(
                    'Latitude: ${visit.latitude}\n'
                    'Longitude: ${visit.longitude}',
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 8,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.notes,
                  size: 20,
                  color: Colors.grey,
                ),
                const SizedBox(
                  width: 8,
                ),
                Expanded(
                  child: Text(
                    'Remark: ${visit.remark}',
                  ),
                ),
              ],
            ),
            const Divider(
              height: 25,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    openVisitForm(
                      visit: visit,
                    );
                  },
                  icon: const Icon(
                    Icons.edit,
                    size: 18,
                  ),
                  label: const Text('Edit'),
                ),
                const SizedBox(
                  width: 10,
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    confirmDelete(
                      visit,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                  icon: const Icon(
                    Icons.delete,
                    size: 18,
                  ),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Employee Visits',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadVisits,
            icon: const Icon(
              Icons.refresh,
            ),
          ),
          IconButton(
            onPressed: logout,
            icon: const Icon(
              Icons.logout,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.all(
              16,
            ),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search employee',
                prefixIcon: const Icon(
                  Icons.search,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : errorMessage.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 60,
                              color: Colors.red,
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Padding(
                              padding: const EdgeInsets.all(
                                20,
                              ),
                              child: Text(
                                errorMessage,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            ElevatedButton(
                              onPressed: loadVisits,
                              child: const Text(
                                'Retry',
                              ),
                            ),
                          ],
                        ),
                      )
                    : filteredVisits.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.location_off,
                                  size: 70,
                                  color: Colors.grey,
                                ),
                                SizedBox(
                                  height: 15,
                                ),
                                Text(
                                  'No visits found',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: loadVisits,
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              itemCount: filteredVisits.length,
                              itemBuilder: (context, index) {
                                return visitCard(
                                  filteredVisits[index],
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          openVisitForm();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Visit'),
      ),
    );
  }
}

class VisitFormScreen extends StatefulWidget {
  final Visit? visit;

  const VisitFormScreen({
    super.key,
    this.visit,
  });

  @override
  State<VisitFormScreen> createState() => _VisitFormScreenState();
}

class _VisitFormScreenState extends State<VisitFormScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();

  final phoneController = TextEditingController();

  final dateController = TextEditingController();

  final latitudeController = TextEditingController();

  final longitudeController = TextEditingController();

  final remarkController = TextEditingController();

  String selectedStatus = 'Pending';

  bool isSaving = false;

  bool isGettingLocation = false;

  bool get isEditing => widget.visit != null;

  @override
  void initState() {
    super.initState();

    if (widget.visit != null) {
      nameController.text = widget.visit!.name;

      phoneController.text = widget.visit!.phone;

      dateController.text = widget.visit!.visitDate;

      latitudeController.text = widget.visit!.latitude.toString();

      longitudeController.text = widget.visit!.longitude.toString();

      selectedStatus = widget.visit!.status;

      remarkController.text = widget.visit!.remark;
    } else {
      dateController.text = formatDate(
        DateTime.now(),
      );
    }
  }

  String formatDate(
    DateTime date,
  ) {
    final day = date.day.toString().padLeft(
          2,
          '0',
        );

    final month = date.month.toString().padLeft(
          2,
          '0',
        );

    return '${date.year}-$month-$day';
  }

  Future<void> selectDate() async {
    final initialDate = DateTime.tryParse(
          dateController.text,
        ) ??
        DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        dateController.text = formatDate(
          pickedDate,
        );
      });
    }
  }

  // Future<void> getCurrentLocation() async {
  //   setState(() {
  //     isGettingLocation = true;
  //   });
  //
  //   try {
  //     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  //
  //     if (!serviceEnabled) {
  //       throw Exception(
  //         'Location service is disabled. Please enable GPS.',
  //       );
  //     }
  //
  //     LocationPermission permission = await Geolocator.checkPermission();
  //
  //     if (permission == LocationPermission.denied) {
  //       permission = await Geolocator.requestPermission();
  //     }
  //
  //     if (permission == LocationPermission.denied ||
  //         permission == LocationPermission.deniedForever) {
  //       throw Exception(
  //         'Location permission is required.',
  //       );
  //     }
  //
  //     final position = await Geolocator.getCurrentPosition(
  //       desiredAccuracy: LocationAccuracy.high,
  //     );
  //
  //     setState(() {
  //       latitudeController.text = position.latitude.toString();
  //
  //       longitudeController.text = position.longitude.toString();
  //     });
  //
  //     if (!mounted) return;
  //
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text(
  //           'Current location captured',
  //         ),
  //       ),
  //     );
  //   } catch (e) {
  //     if (!mounted) return;
  //
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(
  //           e.toString(),
  //         ),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //   } finally {
  //     if (mounted) {
  //       setState(() {
  //         isGettingLocation = false;
  //       });
  //     }
  //   }
  // }

  Future<void> saveVisit() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    final visit = Visit(
      id: widget.visit?.id,
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
      visitDate: dateController.text.trim(),
      latitude: double.parse(
        latitudeController.text.trim(),
      ),
      longitude: double.parse(
        longitudeController.text.trim(),
      ),
      status: selectedStatus,
      remark: remarkController.text.trim(),
    );

    try {
      if (isEditing) {
        await ApiService.updateVisit(
          visit,
        );
      } else {
        await ApiService.createVisit(
          visit,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Visit updated successfully'
                : 'Visit added successfully',
          ),
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Operation failed: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    dateController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    remarkController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Visit' : 'Add Visit',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Employee Name *',
                  prefixIcon: const Icon(
                    Icons.person,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Employee name is required';
                  }

                  return null;
                },
              ),

              const SizedBox(
                height: 18,
              ),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: InputDecoration(
                  labelText: 'Phone Number *',
                  prefixIcon: const Icon(
                    Icons.phone,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Phone number is required';
                  }

                  if (!RegExp(
                    r'^[0-9]{10}$',
                  ).hasMatch(
                    value.trim(),
                  )) {
                    return 'Enter a valid 10 digit phone number';
                  }

                  return null;
                },
              ),

              const SizedBox(
                height: 4,
              ),
              TextFormField(
                controller: dateController,
                readOnly: true,
                onTap: selectDate,
                decoration: InputDecoration(
                  labelText: 'Visit Date *',
                  prefixIcon: const Icon(
                    Icons.calendar_today,
                  ),
                  suffixIcon: const Icon(
                    Icons.arrow_drop_down,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Visit date is required';
                  }

                  return null;
                },
              ),

              const SizedBox(
                height: 18,
              ),
              const Text(
                'Current Location',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 10,
              ),
              TextFormField(
                controller: latitudeController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Latitude',
                  prefixIcon: const Icon(
                    Icons.location_on,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please capture current location';
                  }

                  return null;
                },
              ),

              const SizedBox(
                height: 12,
              ),
              TextFormField(
                controller: longitudeController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Longitude',
                  prefixIcon: const Icon(
                    Icons.location_on,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please capture current location';
                  }

                  return null;
                },
              ),

              const SizedBox(
                height: 12,
              ),
              // OutlinedButton.icon(
              //   onPressed: isGettingLocation ? null : getCurrentLocation,
              //   icon: isGettingLocation
              //       ? const SizedBox(
              //           height: 18,
              //           width: 18,
              //           child: CircularProgressIndicator(
              //             strokeWidth: 2,
              //           ),
              //         )
              //       : const Icon(
              //           Icons.my_location,
              //         ),
              //   label: Text(
              //     isGettingLocation
              //         ? 'Getting Location...'
              //         : 'Get Current Location',
              //   ),
              // ),

              const SizedBox(
                height: 20,
              ),
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: InputDecoration(
                  labelText: 'Status *',
                  prefixIcon: const Icon(
                    Icons.assignment_turned_in,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Pending',
                    child: Text('Pending'),
                  ),
                  DropdownMenuItem(
                    value: 'Completed',
                    child: Text('Completed'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedStatus = value;
                    });
                  }
                },
              ),

              const SizedBox(
                height: 20,
              ),
              TextFormField(
                controller: remarkController,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Remark *',
                  hintText: 'Enter visit remark',
                  alignLabelWithHint: true,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(
                      bottom: 55,
                    ),
                    child: Icon(
                      Icons.notes,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Remark is required';
                  }

                  return null;
                },
              ),

              const SizedBox(
                height: 30,
              ),

              SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveVisit,
                  child: isSaving
                      ? const SizedBox(
                          height: 25,
                          width: 25,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          isEditing ? 'UPDATE VISIT' : 'ADD VISIT',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
