// ignore_for_file: file_names
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:isar/isar.dart';
// ==================================================
import '/database/vault.dart';
import '/services/tracer.dart';
import '/main.dart';
// ==================================================


// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
part 'dbWatcher.g.dart';

// build riverpod providers
// command:  dart run build_runner build --delete-conflicting-outputs
// command:  dart run build_runner watch

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
@Riverpod( keepAlive: true )
class DBWatcher extends _$DBWatcher {

	// ==================================================
	@override
	Stream<void> build() async* {
		Isar isar = ref.read(isarProvider);
		Stream<void> watcher = isar.vaults.watchLazy();

		// the listen here seems to be firing - I can see the tracer in vs code
		watcher.listen(
			(_){ Tracer.marker('DBWatcher', 'watcher'); }
			, onError: (error, stack){ Tracer.marker('DBWatcher', 'error on watcher'); }
			, onDone:  (){ Tracer.marker('DBWatcher', 'watcher done'); }
		);

		yield watcher;
	}
}