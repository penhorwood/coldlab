import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
// ==================================================
import '/database/vault.dart';
import '/database/vaultService.dart';
// ==================================================
import '/services/tracer.dart';
// ==================================================


// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
class DBWatcher {
	static DBWatcher? _instance;
	List<StreamSubscription<void>> subscriptions = [];

	late Isar _isar;
	late ProviderContainer _container;

	// ==================================================
	DBWatcher._();

	// ==================================================
	factory DBWatcher(){
		_instance ??= DBWatcher._();
		return _instance!;
	}

	// ==================================================
	void init({
		   required Isar isar
		 , required ProviderContainer container
	}){
		_isar = isar;
		_container = container;
	}

	// ==================================================
	void setupWatchers() {
		Stream<void> watcher = _isar.vaults.watchLazy();

		StreamSubscription<void> vaultSubscription = watcher.listen( (_) {
			Tracer.marker('dbWatcher', 'listen - run invalidate');
			_container.invalidate(vaultServiceProvider);
		} ) ;

		subscriptions.add(vaultSubscription);
	}

	// ==================================================
	void stopWatchers() {
		for( StreamSubscription<void> s in subscriptions ){
			s.cancel();
		}
	}
}