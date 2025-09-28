// ignore_for_file: file_names
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:isar/isar.dart';
// ==================================================
import '/database/dbWatcher.dart';
import '/database/vault.dart';
// ==================================================
import '/services/tracer.dart';
// ==================================================
import '/main.dart';
// ==================================================


// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
part 'vaultService.g.dart';

// build riverpod providers
// command:  dart run build_runner build --delete-conflicting-outputs
// command:  dart run build_runner watch

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
@riverpod
class VaultService extends _$VaultService {

	// ==================================================
	@override
	Future<Vault> build() async {
		Tracer.marker('VaultService', 'build');

		AsyncValue watcher = ref.watch(dBWatcherProvider);   // I thought watching this here would cause a rebuild

		Isar isar = ref.read(isarProvider);
		Vault? vault = await isar.vaults.where().findFirst();

		if( vault == null ){
			vault = Vault();
			await isar.writeTxn( () async { isar.vaults.put( vault! ); } );
		}

		return vault;
	}
}