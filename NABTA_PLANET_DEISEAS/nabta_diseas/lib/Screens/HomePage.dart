import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nabta_diseas/services/Planet_disease.dart';

class PlantDetectionPage extends StatefulWidget {
  const PlantDetectionPage({super.key});

  @override
  State<PlantDetectionPage> createState() => _PlantDetectionPageState();
}

class _PlantDetectionPageState extends State<PlantDetectionPage> {
  final ImagePicker picker = ImagePicker();
  final PlantApiService apiService = PlantApiService();

  File? selectedImage;
  Map<String, dynamic>? result;

  bool isLoading = false;
  String? errorMessage;

  Future<void> pickImage(ImageSource source) async {
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 85,
    );

    if (image == null) return;

    setState(() {
      selectedImage = File(image.path);
      result = null;
      errorMessage = null;
    });
  }

  Future<void> analyzeImage() async {
    if (selectedImage == null) return;

    setState(() {
      isLoading = true;
      result = null;
      errorMessage = null;
    });

    try {
      final response = await apiService.predictPlant(selectedImage!);

      setState(() {
        result = response;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF5F8F3),
      appBar: AppBar(
        title: Text(
          'NABTA AI 🌱',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Color(0xff287A45),
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Plant Disease Detection',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xff245C36),
              ),
            ),

            SizedBox(height: 8),

            Text(
              'Upload a plant image and let NABTA AI analyze it.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),

            SizedBox(height: 25),

            Container(
              height: 240,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.green.shade100),
              ),
              child: selectedImage == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.eco, size: 65, color: Color(0xff287A45)),
                        SizedBox(height: 12),
                        Text('Choose a plant image'),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.file(selectedImage!, fit: BoxFit.cover),
                    ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: selectedImage == null || isLoading
                  ? null
                  : analyzeImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff287A45),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Analyze Plant', style: TextStyle(fontSize: 16)),
            ),

            if (errorMessage != null) ...[
               SizedBox(height: 20),
              Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ],

            if (result != null) ...[
              const SizedBox(height: 25),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Analysis Result',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),

                      const Text('Predicted Disease'),
                      const SizedBox(height: 5),
                      Text(
                        result!['predicted_class']?.toString() ?? 'Unknown',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff287A45),
                        ),
                      ),

                      const SizedBox(height: 15),

                      Text('Confidence'),
                      const SizedBox(height: 5),
                      Text(
                        '${result!['confidence'] ?? 0}%',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
