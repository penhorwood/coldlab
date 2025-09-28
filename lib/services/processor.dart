import 'package:isar/isar.dart';
// ==================================================
import '/database/worker.dart';
import '/database/vault.dart';
// ==================================================
import '/services/iso.dart';
// ==================================================

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
class Processor {
	final Worker worker = Worker();
	final Isar isar;

//===================================================
	Processor( this.isar ){
		worker.init( isar );
	}

//===================================================
	Future<ISOReply> runner( int count ) async {
		Vault source = worker.getVault();
		Vault vault = source.copyWith( count: count );
		worker.saveVault( vault );

		return ISOReply( status: true );
	}
}