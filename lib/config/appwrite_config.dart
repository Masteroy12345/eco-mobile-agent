import 'package:appwrite/appwrite.dart';

class AppwriteConfig {
  static const String endpoint = 'https://appwrite.kernelforge.codes/v1';
  static const String projectId = '6b0e8422001e741bee56';
  static const String databaseId = 'eco_db';

  static final Client client = Client()
      .setEndpoint(endpoint)
      .setProject(projectId);

  static final Databases databases = Databases(client);
  static final Account account = Account(client);
  static final Storage storage = Storage(client);
}
