import 'package:equatable/equatable.dart';
import 'poi_category.dart';

class User extends Equatable {
  final String phoneNumber;
  final String? firstName;
  final String? lastName;
  final DateTime? createdAt;
  final Map<PoiCategory, int> categoryInteractions;

  const User({
    required this.phoneNumber,
    this.firstName,
    this.lastName,
    this.createdAt,
    this.categoryInteractions = const {},
  });

  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    } else if (firstName != null) {
      return firstName!;
    } else if (lastName != null) {
      return lastName!;
    }
    return 'کاربر نزدیکا';
  }

  User copyWith({
    String? phoneNumber,
    String? firstName,
    String? lastName,
    DateTime? createdAt,
    Map<PoiCategory, int>? categoryInteractions,
  }) {
    return User(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      createdAt: createdAt ?? this.createdAt,
      categoryInteractions: categoryInteractions ?? this.categoryInteractions,
    );
  }

  User incrementCategoryInteraction(PoiCategory category) {
    final Map<PoiCategory, int> newInteractions =
        Map.from(categoryInteractions);
    newInteractions[category] = (newInteractions[category] ?? 0) + 1;
    return copyWith(categoryInteractions: newInteractions);
  }

  @override
  List<Object?> get props => [phoneNumber, firstName, lastName, createdAt, categoryInteractions];
}
