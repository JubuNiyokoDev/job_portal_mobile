import 'package:flutter/material.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:job_portal_mobile/config/theme/app_colors.dart';

class CountryPickerBottomSheet extends StatefulWidget {
  final Function(Country) onCountrySelected;

  const CountryPickerBottomSheet({super.key, required this.onCountrySelected});

  @override
  _CountryPickerBottomSheetState createState() =>
      _CountryPickerBottomSheetState();
}

class _CountryPickerBottomSheetState extends State<CountryPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<Country> _filteredCountries = countries;

  @override
  void initState() {
    super.initState();
    print('CountryPickerBottomSheet: initState');
    _searchController.addListener(_filterCountries);
  }

  @override
  void dispose() {
    print('CountryPickerBottomSheet: dispose');
    _searchController.dispose();
    super.dispose();
  }

  void _filterCountries() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCountries =
          countries.where((country) {
            return country.name.toLowerCase().contains(query) ||
                country.code.toLowerCase().contains(query) ||
                country.dialCode.contains(query);
          }).toList();
      print(
        'CountryPickerBottomSheet: Filtered countries count: ${_filteredCountries.length}',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    print('CountryPickerBottomSheet: build');
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFFFFFFF),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search country',
                prefixIcon: Icon(
                  HugeIcons.strokeRoundedSearch01,
                  color: AppColors.textSecondary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[400]!),
                ),
                filled: true,
                fillColor: Colors.grey[200],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _filteredCountries.length,
                itemBuilder: (context, index) {
                  final country = _filteredCountries[index];
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      print(
                        'CountryPickerBottomSheet: Country tapped: ${country.name}, dialCode: ${country.dialCode}',
                      );
                      widget.onCountrySelected(country);
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    child: ListTile(
                      leading: Text(
                        country.flag,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(
                        country.name,
                        style: TextStyle(color: Colors.black),
                      ),
                      subtitle: Text(
                        country.dialCode,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
