import 'package:isar/isar.dart';
// ==================================================

// command:  dart run build_runner build --delete-conflicting-outputs

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
part 'vault.g.dart';


//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
@collection
class Vault {
	Id id;
	int count = 0;

	// ==================================================
	Vault() : id = Isar.autoIncrement;

	// ==================================================
	Vault._xerox({
		  required this.id
		, required this.count
	});

	// ==================================================
	Vault copyWith({
		int? count
	}){
		return Vault._xerox(
			  id: id
			, count: count ?? this.count
		);
	}
}