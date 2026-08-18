import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_1/service/employee_service.dart';
import 'login_screen.dart';
import 'models/employee.dart';


class VisitListScreen extends StatefulWidget {
  const VisitListScreen({super.key});

  @override
  State<VisitListScreen> createState() =>
      _VisitListScreenState();
}

class _VisitListScreenState
    extends State<VisitListScreen> {
  List<Visit> visits = [];

  List<Visit> filteredVisits = [];

  bool isLoading = true;

  final searchController =
  TextEditingController();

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
    });

    final data =
    await VisitStorage.getVisits();

    if (!mounted) return;

    setState(() {
      visits = data;
      filteredVisits = data;
      isLoading = false;
    });
  }

  void searchVisits() {
    final query =
    searchController.text
        .trim()
        .toLowerCase();

    setState(() {
      filteredVisits =
          visits.where((visit) {
            return visit.name
                .toLowerCase()
                .contains(query) ||
                visit.phone
                    .toLowerCase()
                    .contains(query) ||
                visit.status
                    .toLowerCase()
                    .contains(query) ||
                visit.visitDate
                    .toLowerCase()
                    .contains(query);
          }).toList();
    });
  }

  Future<void> deleteVisit(
      Visit visit,
      ) async {
    if (visit.id == null) return;

    await VisitStorage.deleteVisit(
      visit.id!,
    );

    await loadVisits();

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Visit deleted successfully',
        ),
        behavior:
        SnackBarBehavior.floating,
      ),
    );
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
              child: const Text(
                'Cancel',
              ),
            ),
            ElevatedButton(
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                Colors.red,
                foregroundColor:
                Colors.white,
              ),
              onPressed: () async {
                Navigator.pop(context);

                await deleteVisit(
                  visit,
                );
              },
              child: const Text(
                'Delete',
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> openVisitForm({
    Visit? visit,
  }) async {
    final result =
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            VisitFormScreen(
              visit: visit,
            ),
      ),
    );

    if (result == true) {
      await loadVisits();
    }
  }

  Future<void> logout() async {
    final prefs =
    await SharedPreferences
        .getInstance();

    await prefs.setBool(
      'is_logged_in',
      false,
    );

    await prefs.remove(
      'logged_in_email',
    );

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) =>
        const LoginScreen(),
      ),
          (route) => false,
    );
  }

  Widget statusChip(
      String status,
      ) {
    final completed =
        status.toLowerCase() ==
            'completed';

    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: completed
            ? Colors.green
            .withOpacity(0.12)
            : Colors.orange
            .withOpacity(0.12),
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: completed
              ? Colors.green
              : Colors.orange,
          fontWeight:
          FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget visitCard(
      Visit visit,
      ) {
    return Card(
      margin:
      const EdgeInsets.only(
        bottom: 14,
      ),
      elevation: 1,
      shape:
      RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(18),
      ),
      child: Padding(
        padding:
        const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor:
                  Colors.blue
                      .withOpacity(
                    0.1,
                  ),
                  child: Text(
                    visit.name
                        .isNotEmpty
                        ? visit.name[0]
                        .toUpperCase()
                        : '?',
                    style:
                    const TextStyle(
                      fontWeight:
                      FontWeight.bold,
                      color:
                      Colors.blue,
                      fontSize: 18,
                    ),
                  ),
                ),

                const SizedBox(
                  width: 12,
                ),

                Expanded(
                  child: Text(
                    visit.name,
                    style:
                    const TextStyle(
                      fontSize: 17,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ),

                statusChip(
                  visit.status,
                ),
              ],
            ),

            const SizedBox(
              height: 16,
            ),

            _infoRow(
              Icons.phone_outlined,
              visit.phone,
            ),

            const SizedBox(
              height: 10,
            ),

            _infoRow(
              Icons
                  .calendar_today_outlined,
              visit.visitDate,
            ),

            const SizedBox(
              height: 10,
            ),

            _infoRow(
              Icons
                  .location_on_outlined,
              'Lat: ${visit.latitude.toStringAsFixed(6)}\n'
                  'Lng: ${visit.longitude.toStringAsFixed(6)}',
            ),

            const SizedBox(
              height: 10,
            ),

            _infoRow(
              Icons.notes_outlined,
              visit.remark,
            ),

            const Divider(
              height: 28,
            ),

            Row(
              mainAxisAlignment:
              MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    openVisitForm(
                      visit: visit,
                    );
                  },
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                  ),
                  label:
                  const Text('Edit'),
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
                  style:
                  OutlinedButton
                      .styleFrom(
                    foregroundColor:
                    Colors.red,
                  ),
                  icon: const Icon(
                    Icons
                        .delete_outline,
                    size: 18,
                  ),
                  label:
                  const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
      IconData icon,
      String text,
      ) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: Colors.grey.shade600,
        ),
        const SizedBox(
          width: 10,
        ),
        Expanded(
          child: Text(
            text,
            style:
            const TextStyle(
              fontSize: 14,
            ),
          ),
        ),
      ],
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
            fontWeight:
            FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: loadVisits,
            icon: const Icon(
              Icons.refresh,
            ),
          ),

          IconButton(
            tooltip: 'Logout',
            onPressed: logout,
            icon: const Icon(
              Icons.logout,
            ),
          ),

          const SizedBox(
            width: 6,
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding:
            const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              16,
            ),
            child: TextField(
              controller:
              searchController,
              decoration:
              const InputDecoration(
                hintText:
                'Search employee, phone or status',
                prefixIcon:
                Icon(Icons.search),
              ),
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(
              child:
              CircularProgressIndicator(),
            )
                : filteredVisits.isEmpty
                ? _emptyState()
                : RefreshIndicator(
              onRefresh:
              loadVisits,
              child:
              ListView.builder(
                padding:
                const EdgeInsets
                    .fromLTRB(
                  16,
                  0,
                  16,
                  100,
                ),
                itemCount:
                filteredVisits
                    .length,
                itemBuilder:
                    (context,
                    index) {
                  return visitCard(
                    filteredVisits[
                    index],
                  );
                },
              ),
            ),
          ),
        ],
      ),

      floatingActionButton:
      FloatingActionButton
          .extended(
        onPressed: () {
          openVisitForm();
        },
        icon: const Icon(
          Icons.add,
        ),
        label:
        const Text('Add Visit'),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding:
        const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Container(
              height: 90,
              width: 90,
              decoration:
              BoxDecoration(
                color: Colors.blue
                    .withOpacity(0.08),
                shape:
                BoxShape.circle,
              ),
              child: const Icon(
                Icons
                    .location_off_outlined,
                size: 45,
                color: Colors.blue,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            const Text(
              'No visits found',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            const Text(
              'Add your first employee visit to get started.',
              textAlign:
              TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            ElevatedButton.icon(
              onPressed: () {
                openVisitForm();
              },
              icon: const Icon(
                Icons.add,
              ),
              label:
              const Text('Add Visit'),
            ),
          ],
        ),
      ),
    );
  }
}


class VisitFormScreen
    extends StatefulWidget {
  final Visit? visit;

  const VisitFormScreen({
    super.key,
    this.visit,
  });

  @override
  State<VisitFormScreen> createState() =>
      _VisitFormScreenState();
}

class _VisitFormScreenState
    extends State<VisitFormScreen> {
  final formKey =
  GlobalKey<FormState>();

  final nameController =
  TextEditingController();

  final phoneController =
  TextEditingController();

  final dateController =
  TextEditingController();

  final latitudeController =
  TextEditingController();

  final longitudeController =
  TextEditingController();

  final remarkController =
  TextEditingController();

  String selectedStatus =
      'Pending';

  bool isSaving = false;

  bool isGettingLocation = false;

  bool get isEditing =>
      widget.visit != null;

  @override
  void initState() {
    super.initState();

    if (widget.visit != null) {
      nameController.text =
          widget.visit!.name;

      phoneController.text =
          widget.visit!.phone;

      dateController.text =
          widget.visit!.visitDate;

      latitudeController.text =
          widget.visit!.latitude
              .toString();

      longitudeController.text =
          widget.visit!.longitude
              .toString();

      selectedStatus =
          widget.visit!.status;

      remarkController.text =
          widget.visit!.remark;
    } else {
      dateController.text =
          formatDate(
            DateTime.now(),
          );



    }
  }

  String formatDate(
      DateTime date,
      ) {
    final day = date.day
        .toString()
        .padLeft(2, '0');

    final month = date.month
        .toString()
        .padLeft(2, '0');

    return '${date.year}-$month-$day';
  }

  Future<void> selectDate() async {
    final initialDate =
        DateTime.tryParse(
          dateController.text,
        ) ??
            DateTime.now();

    final pickedDate =
    await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        dateController.text =
            formatDate(
              pickedDate,
            );
      });
    }
  }

  // Future<void>
  // getCurrentLocation() async {
  //   if (!mounted) return;
  //
  //   setState(() {
  //     isGettingLocation = true;
  //   });
  //
  //   try {
  //     bool serviceEnabled =
  //     await Geolocator
  //         .isLocationServiceEnabled();
  //
  //     if (!serviceEnabled) {
  //       throw Exception(
  //         'Location service is disabled. Please enable GPS.',
  //       );
  //     }
  //
  //     LocationPermission permission =
  //     await Geolocator
  //         .checkPermission();
  //
  //     if (permission ==
  //         LocationPermission.denied) {
  //       permission =
  //       await Geolocator
  //           .requestPermission();
  //     }
  //
  //     if (permission ==
  //         LocationPermission
  //             .denied ||
  //         permission ==
  //             LocationPermission
  //                 .deniedForever) {
  //       throw Exception(
  //         'Location permission is required.',
  //       );
  //     }
  //
  //     final position =
  //     await Geolocator
  //         .getCurrentPosition(
  //       locationSettings:
  //       const LocationSettings(
  //         accuracy:
  //         LocationAccuracy.high,
  //       ),
  //     );
  //
  //     if (!mounted) return;
  //
  //     setState(() {
  //       latitudeController.text =
  //           position.latitude
  //               .toString();
  //
  //       longitudeController.text =
  //           position.longitude
  //               .toString();
  //     });
  //
  //     ScaffoldMessenger.of(context)
  //         .showSnackBar(
  //       const SnackBar(
  //         content: Text(
  //           'Current location captured',
  //         ),
  //         behavior:
  //         SnackBarBehavior.floating,
  //       ),
  //     );
  //   } catch (e) {
  //     if (!mounted) return;
  //
  //     ScaffoldMessenger.of(context)
  //         .showSnackBar(
  //       SnackBar(
  //         content: Text(
  //           e.toString(),
  //         ),
  //         backgroundColor: Colors.red,
  //         behavior:
  //         SnackBarBehavior.floating,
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
    if (!formKey.currentState!
        .validate()) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final visit = Visit(
        id: widget.visit?.id ??
            DateTime.now()
                .millisecondsSinceEpoch,

        name: nameController.text
            .trim(),

        phone: phoneController.text
            .trim(),

        visitDate:
        dateController.text.trim(),

        latitude: double.parse(
          latitudeController.text
              .trim(),
        ),

        longitude: double.parse(
          longitudeController.text
              .trim(),
        ),

        status: selectedStatus,

        remark: remarkController.text
            .trim(),
      );

      if (isEditing) {
        await VisitStorage
            .updateVisit(
          visit,
        );
      } else {
        await VisitStorage
            .addVisit(
          visit,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Visit updated successfully'
                : 'Visit added successfully',
          ),
          behavior:
          SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Operation failed: $e',
          ),
          backgroundColor: Colors.red,
          behavior:
          SnackBarBehavior.floating,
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
          isEditing
              ? 'Edit Visit'
              : 'Add Visit',
          style: const TextStyle(
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),

      body:
      SingleChildScrollView(
        padding:
        const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment
                .stretch,
            children: [
              _sectionTitle(
                'Employee Details',
                Icons.person_outline,
              ),

              const SizedBox(
                height: 14,
              ),

              TextFormField(
                controller:
                nameController,
                textCapitalization:
                TextCapitalization
                    .words,
                decoration:
                const InputDecoration(
                  labelText:
                  'Employee Name *',
                  prefixIcon:
                  Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null ||
                      value
                          .trim()
                          .isEmpty) {
                    return 'Employee name is required';
                  }

                  return null;
                },
              ),

              const SizedBox(
                height: 18,
              ),

              TextFormField(
                controller:
                phoneController,
                keyboardType:
                TextInputType.phone,
                maxLength: 10,
                decoration:
                const InputDecoration(
                  labelText:
                  'Phone Number *',
                  prefixIcon:
                  Icon(Icons.phone),
                  counterText: '',
                ),
                validator: (value) {
                  if (value == null ||
                      value
                          .trim()
                          .isEmpty) {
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
                height: 18,
              ),

              _sectionTitle(
                'Visit Details',
                Icons.event_note_outlined,
              ),

              const SizedBox(
                height: 14,
              ),

              TextFormField(
                controller:
                dateController,
                readOnly: true,
                onTap: selectDate,
                decoration:
                const InputDecoration(
                  labelText:
                  'Visit Date *',
                  prefixIcon: Icon(
                    Icons
                        .calendar_today_outlined,
                  ),
                  suffixIcon: Icon(
                    Icons
                        .arrow_drop_down,
                  ),
                ),
                validator: (value) {
                  if (value == null ||
                      value
                          .trim()
                          .isEmpty) {
                    return 'Visit date is required';
                  }

                  return null;
                },
              ),

              const SizedBox(
                height: 22,
              ),

              _sectionTitle(
                'Current Location',
                Icons.location_on_outlined,
              ),

              const SizedBox(
                height: 14,
              ),

              TextFormField(
                controller:
                latitudeController,
                readOnly: true,
                decoration:
                const InputDecoration(
                  labelText:
                  'Latitude *',
                  prefixIcon: Icon(
                    Icons
                        .location_on_outlined,
                  ),
                ),
                validator: (value) {
                  if (value == null ||
                      value
                          .trim()
                          .isEmpty) {
                    return 'Please capture current location';
                  }

                  return null;
                },
              ),

              const SizedBox(
                height: 14,
              ),

              TextFormField(
                controller:
                longitudeController,
                readOnly: true,
                decoration:
                const InputDecoration(
                  labelText:
                  'Longitude *',
                  prefixIcon: Icon(
                    Icons
                        .location_on_outlined,
                  ),
                ),
                validator: (value) {
                  if (value == null ||
                      value
                          .trim()
                          .isEmpty) {
                    return 'Please capture current location';
                  }

                  return null;
                },
              ),

              const SizedBox(
                height: 14,
              ),

              // OutlinedButton.icon(
              //   onPressed:
              //   isGettingLocation
              //       ? null
              //       : getCurrentLocation,
              //   icon: isGettingLocation
              //       ? const SizedBox(
              //     height: 18,
              //     width: 18,
              //     child:
              //     CircularProgressIndicator(
              //       strokeWidth: 2,
              //     ),
              //   )
              //       : const Icon(
              //     Icons.my_location,
              //   ),
              //   label: Text(
              //     isGettingLocation
              //         ? 'Getting Location...'
              //         : 'Get Current Location',
              //   ),
              // ),

              const SizedBox(
                height: 22,
              ),

              DropdownButtonFormField<
                  String>(
                value: selectedStatus,
                decoration:
                const InputDecoration(
                  labelText:
                  'Status *',
                  prefixIcon: Icon(
                    Icons
                        .assignment_turned_in_outlined,
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Pending',
                    child:
                    Text('Pending'),
                  ),
                  DropdownMenuItem(
                    value: 'Completed',
                    child: Text(
                      'Completed',
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedStatus =
                          value;
                    });
                  }
                },
              ),

              const SizedBox(
                height: 22,
              ),

              _sectionTitle(
                'Remark',
                Icons.notes_outlined,
              ),

              const SizedBox(
                height: 14,
              ),

              TextFormField(
                controller:
                remarkController,
                maxLines: 4,
                textCapitalization:
                TextCapitalization
                    .sentences,
                decoration:
                const InputDecoration(
                  labelText:
                  'Visit Remark *',
                  hintText:
                  'Enter visit remark',
                  alignLabelWithHint:
                  true,
                  prefixIcon:
                  Padding(
                    padding:
                    EdgeInsets.only(
                      bottom: 60,
                    ),
                    child: Icon(
                      Icons
                          .notes_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null ||
                      value
                          .trim()
                          .isEmpty) {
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
                child:
                ElevatedButton(
                  onPressed:
                  isSaving
                      ? null
                      : saveVisit,
                  child: isSaving
                      ? const SizedBox(
                    height: 24,
                    width: 24,
                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Text(
                    isEditing
                        ? 'UPDATE VISIT'
                        : 'ADD VISIT',
                    style:
                    const TextStyle(
                      fontSize: 16,
                      fontWeight:
                      FontWeight
                          .bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(
      String title,
      IconData icon,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 21,
          color: Colors.blue,
        ),
        const SizedBox(
          width: 8,
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ],
    );
  }
}