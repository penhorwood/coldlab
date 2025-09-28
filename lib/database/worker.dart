import 'package:isar/isar.dart';
// ==================================================
import '/database/vault.dart';
// ==================================================
import '/services/tracer.dart';
// ==================================================


//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
class Worker {
	static Worker? instance;
	Isar? isar;

	// ==================================================
	Worker._();

	// ==================================================
	factory Worker(){
		instance ??= Worker._();
		return instance!;
	}

	//===================================================
	void init( Isar isar ) {
		this.isar ??= isar;
	}

	//===================================================
	Vault getVault(){
		Vault? vault;

		if( isar != null ){
			vault = isar!.vaults.where().findFirstSync();
		}

		if( vault == null ){
			vault = Vault();
			saveVault( vault );
		}

		return vault;
	}

	//===================================================
	Future<void> saveVault( Vault vault ) async {
		Tracer.marker( 'worker', 'saveVault | ID: ${vault.id} | count: ${vault.count}' );

		if( isar == null ){
			return;
		}

		isar!.writeTxnSync(() {
			isar!.vaults.putSync( vault );
		});
	}
}