import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
// ==================================================
import '/database/vault.dart';
// ==================================================
import '/services/folders.dart';
// ==================================================


// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
class Initialization {
	static Initialization? _instance;

	// ==================================================
	Initialization._();

	// ==================================================
	factory Initialization(){
		_instance ??= Initialization._();
		return _instance!;
	}

	// ==================================================
	Future<Folders> initFolders() async {
		return Folders.instance();
	}

	// ==================================================
	Future<Isar> initIsar( String dbFolder ) async {
		Isar isar = await Isar.open(
			[VaultSchema]
			, inspector: kReleaseMode ? false : true
			, directory: dbFolder
			, maxSizeMiB: 1024
		);

		return isar;
	}

	// ==================================================
	Future<Map> primer() async {
		WidgetsFlutterBinding.ensureInitialized();
		return doInit();
	}

	// ==================================================
	Future<Map> isoPrimer() async {
		return doInit();
	}

	// ==================================================
	Future<Map> doInit() async {
		final Map primed = {};
		final Folders folders = await initFolders();
		final Isar isar = await initIsar( folders.dbFolder );

		primed['folders'] = folders;
		primed['isar'] = isar;

		return primed;
	}
}