import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../models/employee_model.dart';

abstract class EmployeeRemoteDataSource {
  Future<List<EmployeeModel>> getEmployees();
}

@LazySingleton(as: EmployeeRemoteDataSource)
class EmployeeRemoteDataSourceImpl implements EmployeeRemoteDataSource {
  final Dio client;

  EmployeeRemoteDataSourceImpl(this.client);

  @override
  Future<List<EmployeeModel>> getEmployees() async {
    try {
      final response = await client.get('/employees');

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        List<dynamic> list = [];

        // Handle different response wrapper formats
        if (data is Map) {
          // Try to extract list from common keys
          if (data['data'] != null && data['data'] is List) {
            list = data['data'];
          } else if (data['data'] != null && data['data']['employees'] != null && data['data']['employees'] is List) {
            list = data['data']['employees'];
          } else if (data['employees'] != null && data['employees'] is List) {
            list = data['employees'];
          } else if (data['results'] != null && data['results'] is List) {
            list = data['results'];
          } else {
            // If the map itself contains the employee data directly
            // Convert the map values to a list if they look like employee objects
            final values = data.values.where((v) => v is Map<String, dynamic>).toList();
            if (values.isNotEmpty) {
              list = values;
            } else {
              throw ServerFailure('Invalid response format: Expected list of employees');
            }
          }
        } else if (data is List) {
          list = data;
        } else {
          throw ServerFailure('Invalid response format: Expected List or Map with data');
        }

        return list
            .map((e) => EmployeeModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerFailure(
          'Failed to load employees: ${response.statusMessage ?? 'Unknown error'}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final message =
            e.response?.data?['message'] ??
            e.response?.statusMessage ??
            'Server error occurred';
        throw ServerFailure('Failed to load employees: $message');
      } else {
        throw ServerFailure(
          e.message ?? 'Network error: Unable to connect to server',
        );
      }
    } catch (e) {
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }
}
