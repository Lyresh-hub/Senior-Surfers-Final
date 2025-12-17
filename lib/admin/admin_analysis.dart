// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'admin_newuserchart.dart';

class AnalysisPage extends StatefulWidget {
  const AnalysisPage({super.key});

  @override
  State<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends State<AnalysisPage> {
  // Supabase client
  final supabase = Supabase.instance.client;

  // User count state
  int userCount = 0;
  bool isLoading = true;
  String? errorMessage;
  double? growthRate;

  // New users data for bar chart
  List<UserGrowthData> userGrowthData = [];
  bool isLoadingChart = true;

  @override
  void initState() {
    super.initState();
    fetchUserCount();
    fetchUserGrowthData();
  }

  // Function to fetch user count from Supabase
  Future<void> fetchUserCount() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Get current user count
      final response = await supabase.from('users').select('id');

      // Get count from one month ago for growth calculation
      final DateTime oneMonthAgo = DateTime.now().subtract(
        const Duration(days: 30),
      );
      final pastResponse = await supabase
          .from('users')
          .select('id')
          .lt('created_at', oneMonthAgo.toIso8601String());

      // Calculate current count and growth rate
      final currentCount = response.length;
      final pastCount = pastResponse.length;

      double growth = 0;
      if (pastCount > 0) {
        growth = ((currentCount - pastCount) / pastCount) * 100;
      }

      setState(() {
        userCount = currentCount;
        growthRate = growth;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load user count: ${e.toString()}';
        isLoading = false;
      });
      debugPrint('Error fetching user count: $e');
    }
  }

  // Function to fetch user growth data (new users over time)
  Future<void> fetchUserGrowthData() async {
    try {
      setState(() {
        isLoadingChart = true;
      });

      // Get data for the last 6 months
      final now = DateTime.now();
      final sixMonthsAgo = DateTime(now.year, now.month - 6, 1);

      // Format date to ISO string for Supabase query
      final fromDate = sixMonthsAgo.toIso8601String();

      // Query users created after our starting date
      final response = await supabase
          .from('users')
          .select('created_at')
          .gte('created_at', fromDate)
          .order('created_at', ascending: true);

      // Group by month
      Map<String, int> monthlyCounts = {};

      // Initialize the last 6 months with zero counts
      for (int i = 5; i >= 0; i--) {
        final month = DateTime(now.year, now.month - i, 1);
        final monthKey = DateFormat('yyyy-MM').format(month);
        monthlyCounts[monthKey] = 0;
      }

      // Count users by creation month
      for (final user in response) {
        final createdAt = DateTime.parse(user['created_at']);
        final monthKey = DateFormat('yyyy-MM').format(createdAt);

        if (monthlyCounts.containsKey(monthKey)) {
          monthlyCounts[monthKey] = (monthlyCounts[monthKey] ?? 0) + 1;
        } else {
          monthlyCounts[monthKey] = 1;
        }
      }

      // Convert to our data class format
      List<UserGrowthData> data = [];
      monthlyCounts.forEach((monthKey, count) {
        final parts = monthKey.split('-');
        final month = DateTime(int.parse(parts[0]), int.parse(parts[1]), 1);
        data.add(UserGrowthData(month: month, newUsers: count));
      });

      // Sort by date
      data.sort((a, b) => a.month.compareTo(b.month));

      setState(() {
        userGrowthData = data;
        isLoadingChart = false;
      });
    } catch (e) {
      debugPrint('Error fetching user growth data: $e');
      setState(() {
        isLoadingChart = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FF),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fixed header section
            const Padding(
              padding: EdgeInsets.only(bottom: 24.0),
              child: Text(
                'Data Analysis',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF27445D),
                ),
              ),
            ),

            // User count tracking box
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16.0),
              padding: const EdgeInsets.symmetric(
                vertical: 14.0,
                horizontal: 20.0,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
                border: Border.all(
                  color: const Color(0xFF3B6EA5).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B6EA5).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: const Icon(
                      Icons.people,
                      color: Color(0xFF3B6EA5),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Users',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey,
                        ),
                      ),
                      if (isLoading)
                        const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF3B6EA5),
                            ),
                          ),
                        )
                      else if (errorMessage != null)
                        const Text(
                          'Error loading data',
                          style: TextStyle(fontSize: 16, color: Colors.red),
                        )
                      else
                        Text(
                          userCount.toString(),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3B6EA5),
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  if (!isLoading && errorMessage == null && growthRate != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: growthRate! >= 0
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            growthRate! >= 0
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            size: 14,
                            color: growthRate! >= 0 ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${growthRate!.toStringAsFixed(1)}%',
                            style: TextStyle(
                              color:
                                  growthRate! >= 0 ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (isLoading || errorMessage != null)
                    Container(
                      width: 70,
                    ),
                ],
              ),
            ),

            // Refresh button
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  fetchUserCount();
                  fetchUserGrowthData();
                },
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Refresh'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF3B6EA5),
                ),
              ),
            ),

            // Analytics Overview Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: const Text(
                'Analytics Overview',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3B6EA5),
                ),
              ),
            ),

            // Scrollable content area
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // New Users Bar Chart
                    Container(
                      height: 320,
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 20.0),
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                        border: Border.all(
                          color: const Color(0xFF3B6EA5).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Senior Surfers',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3B6EA5),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Monthly growth analysis',
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          if (isLoadingChart)
                            const Expanded(
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else
                            Expanded(
                              child: UserGrowthChart(data: userGrowthData),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}