import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _masterPasswordKey = 'master_password_hash';
  static const _securityQuestionKey = 'security_question';
  static const _securityAnswerKey = 'security_answer_hash';
  static const _emailKey = 'user_email';
  static const _nameKey = 'user_name';

  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  static Future<bool> hasMasterPassword() async {
    final hash = await _storage.read(key: _masterPasswordKey);
    return hash != null;
  }

  static Future<void> setMasterPassword(String name, String email, String password, String question, String answer) async {
    await _storage.write(key: _masterPasswordKey, value: _hashPassword(password));
    await _storage.write(key: _emailKey, value: email.toLowerCase().trim());
    await _storage.write(key: _nameKey, value: name.trim());
    await _storage.write(key: _securityQuestionKey, value: question);
    await _storage.write(key: _securityAnswerKey, value: _hashPassword(answer.toLowerCase().trim()));
  }


  static Future<String?> getSecurityQuestion() async {
    return await _storage.read(key: _securityQuestionKey);
  }


  static Future<bool> verifySecurityAnswer(String answer) async {
    final storedHash = await _storage.read(key: _securityAnswerKey);
    if (storedHash == null) return false;
    return _hashPassword(answer.toLowerCase().trim()) == storedHash;
  }

  static Future<void> resetPassword(String newPassword) async {
    await _storage.write(key: _masterPasswordKey, value: _hashPassword(newPassword));
  }


  static Future<bool> verifyCredentials(String email, String password) async {
    final storedHash = await _storage.read(key: _masterPasswordKey);
    final storedEmail = await _storage.read(key: _emailKey);
    if (storedHash == null || storedEmail == null) return false;
    final emailMatch = storedEmail == email.toLowerCase().trim();
    final passwordMatch = _hashPassword(password) == storedHash;
    return emailMatch && passwordMatch;
  }

  static Future<String?> getUserName() async {
    return await _storage.read(key: _nameKey);
  }

  static Future<void> clearMasterPassword() async {
    await _storage.deleteAll(); 
  }
}