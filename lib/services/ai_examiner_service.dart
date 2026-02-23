import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/evaluation_result.dart';

/// Service for AI-powered examination and answer evaluation
class AIExaminerService {
  final String apiKey;
  late final GenerativeModel _model;

  AIExaminerService({required this.apiKey}) {
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 2048,
      ),
    );
  }

  /// Evaluate a student's answer for a given question
  ///
  /// Returns [EvaluationResult] with detailed scoring and feedback
  Future<EvaluationResult> evaluateAnswer({
    required String question,
    required String studentAnswer,
  }) async {
    if (studentAnswer.trim().isEmpty) {
      throw Exception('Student answer cannot be empty');
    }

    final prompt = _buildEvaluationPrompt(question, studentAnswer);

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final responseText = response.text;

      if (responseText == null || responseText.isEmpty) {
        throw Exception('Empty response from AI model');
      }

      return _parseEvaluationResponse(responseText);
    } catch (e) {
      throw Exception('Failed to evaluate answer: $e');
    }
  }

  /// Build structured prompt for answer evaluation
  String _buildEvaluationPrompt(String question, String studentAnswer) {
    return '''
You are an AI examiner for a learning and examination application.

Your task is to evaluate a student's written answer for a subjective question and provide detailed scoring.

**Question:**
$question

**Student Answer:**
$studentAnswer

**Evaluation Guidelines:**
1. Check whether the answer is relevant to the given question
2. Evaluate clarity of ideas and logical flow
3. Assess structure (introduction, body, conclusion where applicable)
4. Check grammar, spelling, and sentence formation
5. Evaluate vocabulary and expression quality
6. Do not reject creative answers if they are relevant to the topic

**Provide your evaluation in the following JSON format:**
{
  "score": <total score out of 100>,
  "percentage": <percentage score>,
  "criteria": {
    "relevance": <score out of 20>,
    "clarity": <score out of 20>,
    "structure": <score out of 20>,
    "grammar": <score out of 20>,
    "vocabulary": <score out of 20>
  },
  "feedback": "<detailed feedback explaining the scoring>",
  "overallRemarks": "<summary remarks about the answer>"
}

**Important:** Return ONLY valid JSON, no additional text before or after.
''';
  }

  /// Parse AI response and extract evaluation result
  EvaluationResult _parseEvaluationResponse(String responseText) {
    try {
      // Clean up the response - remove markdown code blocks if present
      String cleanedResponse = responseText.trim();

      // Remove markdown code block markers
      if (cleanedResponse.startsWith('```json')) {
        cleanedResponse = cleanedResponse.substring(7);
      } else if (cleanedResponse.startsWith('```')) {
        cleanedResponse = cleanedResponse.substring(3);
      }

      if (cleanedResponse.endsWith('```')) {
        cleanedResponse = cleanedResponse.substring(
          0,
          cleanedResponse.length - 3,
        );
      }

      cleanedResponse = cleanedResponse.trim();

      // Parse JSON
      final Map<String, dynamic> json = jsonDecode(cleanedResponse);

      return EvaluationResult.fromJson(json);
    } catch (e) {
      throw Exception(
        'Failed to parse evaluation response: $e\nResponse: $responseText',
      );
    }
  }
}
