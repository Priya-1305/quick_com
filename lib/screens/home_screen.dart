import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../logic/blocs/auth_bloc.dart';
import '../logic/blocs/location_bloc.dart';
import '../logic/blocs/product_bloc.dart';
import '../logic/blocs/payment_bloc.dart';
import '../data_seeder.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  final List<String> _cities = const [
    'Delhi',
    'Mumbai',
    'Bangalore',
    'Pune',
    'Hyderabad',
    'Noida',
    'Kolkata',
  ];

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // When location is loaded, fetch products for that region
        BlocListener<LocationBloc, LocationState>(
          listener: (context, state) {
            if (state is LocationLoaded) {
              context.read<ProductBloc>().add(FetchProducts(state.city));
            }
          },
        ),
        // Handle payment success/failure notifications
        BlocListener<PaymentBloc, PaymentState>(
          listener: (context, state) {
            if (state is PaymentSuccessState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Payment Successful! ID: ${state.paymentId}"),
                  backgroundColor: Colors.green,
                ),
              );
            } else if (state is PaymentFailureState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Payment Failed: ${state.message}"),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quick Ecom'),
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              tooltip: 'Seed Data',
              onPressed: () async {
                await DataSeeder.seedProducts();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Products seeded')),
                );
              },
              icon: const Icon(Icons.cloud_upload),
            ),
            IconButton(
              tooltip: 'Refresh Location',
              onPressed: () {
                context.read<LocationBloc>().add(DetectLocation());
              },
              icon: const Icon(Icons.my_location),
            ),
            IconButton(
              tooltip: 'Logout',
              onPressed: () {
                context.read<AuthBloc>().add(SignOutRequested());
              },
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: Column(
          children: [
            // 🔹 LOCATION HEADER
            BlocBuilder<LocationBloc, LocationState>(
              builder: (context, state) {
                String city = "Detecting...";
                bool isLoading = state is LocationLoading;

                if (state is LocationLoaded) {
                  city = state.city;
                } else if (state is LocationError) {
                  city = "Error";
                }

                return Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.deepPurple.shade50,
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Colors.deepPurple,
                          ),
                          const SizedBox(width: 8),
                          isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  city,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.deepPurple,
                                  ),
                                ),
                        ],
                      ),
                      BlocBuilder<ProductBloc, ProductState>(
                        builder: (context, productState) {
                          int count = 0;
                          if (productState is ProductLoaded) {
                            count = productState.products.length;
                          }
                          return Text(
                            'Available: $count / 20',
                            style: const TextStyle(
                              color: Colors.deepPurple,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),

            // 🔹 CITY SELECTOR
            SizedBox(
              height: 60,
              child: BlocBuilder<LocationBloc, LocationState>(
                builder: (context, state) {
                  String currentCity = "";
                  if (state is LocationLoaded) {
                    currentCity = state.city;
                  }

                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _cities.length,
                    itemBuilder: (context, index) {
                      final city = _cities[index];
                      final isSelected = currentCity == city;

                      return Padding(
                        padding: const EdgeInsets.all(8),
                        child: FilterChip(
                          label: Text(city),
                          selected: isSelected,
                          onSelected: (_) {
                            context.read<LocationBloc>().add(SelectCity(city));
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // 🔹 PRODUCT LIST
            Expanded(
              child: BlocBuilder<ProductBloc, ProductState>(
                builder: (context, state) {
                  if (state is ProductLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is ProductError) {
                    return Center(child: Text(state.message));
                  }

                  if (state is ProductLoaded) {
                    final products = state.products;

                    if (products.isEmpty) {
                      return const Center(
                        child: Text("No products available in this region"),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];

                        return Card(
                          child: ListTile(
                            leading: Image.network(
                              product.imageUrl,
                              width: 60,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.image),
                            ),
                            title: Text(product.name),
                            subtitle: Text("₹${product.price}"),
                            trailing: BlocBuilder<PaymentBloc, PaymentState>(
                              builder: (context, paymentState) {
                                final isProcessing =
                                    paymentState is PaymentProcessing;
                                return ElevatedButton(
                                  onPressed: isProcessing
                                      ? null
                                      : () {
                                          context.read<PaymentBloc>().add(
                                            StartPayment(product),
                                          );
                                        },
                                  child: isProcessing
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text("Buy"),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    );
                  }

                  return const Center(
                    child: Text("Select a location to see products"),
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
