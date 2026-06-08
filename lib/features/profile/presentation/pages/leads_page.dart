import 'package:flutter/material.dart';

class LeadModel {
  final String id;
  final String carImage;
  final String carTitle;
  final String timeAgo;
  final String kilometers;
  final String transmission;
  final String fuelType;
  final String price;

  LeadModel({
    required this.id,
    required this.carImage,
    required this.carTitle,
    required this.timeAgo,
    required this.kilometers,
    required this.transmission,
    required this.fuelType,
    required this.price,
  });
}

class LeadsPage extends StatelessWidget {
  const LeadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Premium Mock Leads
    final List<LeadModel> leads = [
      LeadModel(
        id: '1',
        carImage: 'assets/images/buy_car1.png',
        carTitle: '2017 Tata Tiago 1.2 Revotron',
        timeAgo: '2 min ago...',
        kilometers: '11,000 Kms',
        transmission: 'Manual',
        fuelType: 'Petrol',
        price: '₹3.55 Lakh',
      ),
      LeadModel(
        id: '2',
        carImage: 'assets/images/buy_car2.png',
        carTitle: '2019 Hyundai Creta 1.6 VTVT',
        timeAgo: '15 min ago...',
        kilometers: '35,000 Kms',
        transmission: 'Manual',
        fuelType: 'Petrol',
        price: '₹9.80 Lakh',
      ),
      LeadModel(
        id: '3',
        carImage: 'assets/images/buy_car3.png',
        carTitle: '2021 Mahindra Thar LX 4-Str',
        timeAgo: '1 hour ago...',
        kilometers: '18,500 Kms',
        transmission: 'Automatic',
        fuelType: 'Diesel',
        price: '₹14.25 Lakh',
      ),
      LeadModel(
        id: '4',
        carImage: 'assets/images/recommended_car1.png',
        carTitle: '2018 Maruti Suzuki Swift VXI',
        timeAgo: '3 hours ago...',
        kilometers: '42,000 Kms',
        transmission: 'Manual',
        fuelType: 'Petrol',
        price: '₹5.15 Lakh',
      ),
      LeadModel(
        id: '5',
        carImage: 'assets/images/recommended_car2.png',
        carTitle: '2020 Honda Civic ZX CVT',
        timeAgo: '1 day ago...',
        kilometers: '24,000 Kms',
        transmission: 'Automatic',
        fuelType: 'Petrol',
        price: '₹17.90 Lakh',
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Custom Header matching the screenshot
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F2),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Color(0xFF2D2F3A),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  const Text(
                    'Leads',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2D2F3A),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Leads List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                itemCount: leads.length,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  final lead = leads[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Car Image Container
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 100,
                            height: 70,
                            color: const Color(0xFFF7F7F7),
                            child: Image.asset(
                              lead.carImage,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.directions_car_rounded,
                                  color: Colors.grey,
                                  size: 30,
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Lead Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lead.timeAgo,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                lead.carTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF2D2F3A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${lead.kilometers} • ${lead.transmission} • ${lead.fuelType}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                lead.price,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF2D2F3A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
