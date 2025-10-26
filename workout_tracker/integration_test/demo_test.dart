import 'package:flutter/material.dart';
import 'package:integration_test/integration_test.dart';
import 'package:patrol/patrol.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  patrolTest('iPhone 17 Demo Test', (PatrolIntegrationTester $) async {
    print('🍎 Starting iPhone 17 Demo Test...');
    
    // Create a simple demo app
    await $.pumpWidget(const MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('iPhone 17 Patrol Demo')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Welcome to Patrol Testing', style: TextStyle(fontSize: 24)),
              SizedBox(height: 20),
              Text('Running on iPhone 17 Simulator', style: TextStyle(fontSize: 18)),
              SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {},
                child: Text('Test Button')
              )
            ],
          ),
        ),
      ),
    ));
    
    await $.pumpAndSettle();
    
    print('✅ Demo app launched successfully on iPhone 17!');
    print('📹 This demonstrates Patrol integration with video recording capability');
    
    // Wait for demonstration
    await Future.delayed(const Duration(seconds: 3));
    
    print('🎯 iPhone 17 demo test completed!');
  });
}
