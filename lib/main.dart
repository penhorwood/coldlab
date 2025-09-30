import 'dart:isolate';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
// ==================================================
import 'database/dbwatcher.dart';
// ==================================================
import '/services/initialization.dart';
import '/services/iso.dart';
import '/services/tracer.dart';
// ==================================================
import '/homepage.dart';
// ==================================================

final isarProvider = Provider<Isar>( (ref){ throw UnimplementedError(); } );

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
void main() async {
	final Initialization initializer = Initialization();
	final DBWatcher dbWatcher = DBWatcher();
	Map primed = await initializer.primer();
	Isar isar = primed['isar'];

	final ProviderContainer container = ProviderContainer(
		overrides: [
			isarProvider.overrideWith( (ref){return isar;} )
		]
	);

	dbWatcher.init( isar: isar, container: container );

	runApp(
		UncontrolledProviderScope(
			container: container
			, child: Counter()
		)
	);
}

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
class Counter extends StatefulWidget {

	const Counter({
		super.key
	});

	// ==================================================
	@override
	CounterState createState() => CounterState();
}

class CounterState extends State<Counter> {
	final DBWatcher dbWatcher = DBWatcher();

	// ==================================================
	@override
	void initState(){
		super.initState();
		dbWatcher.setupWatchers();
	}

	// ==================================================
	@override
	void dispose(){
		dbWatcher.stopWatchers();
		super.dispose();
	}

	// ==================================================
	@override
	Widget build(BuildContext context) {
		return MaterialApp(
			title: 'Flutter Demo'
			, theme: ThemeData(
				 colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrangeAccent)
			)
			, home: const HomePage()
		);
	}
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
Future<void>
isoUpdate({ required int count }) async {
	Tracer.marker( 'main', 'isoUpdate | started' );

	final ISORunner runner = await isoGenerator( 'mainConnector' );
	final ReceivePort isoResponse = ReceivePort();

	final ISOPacket packet = ISOPacket( isoResponse.sendPort, count );
	runner.isoConnect.send( packet );

	ISOReply reply = await isoResponse.first;

	isoResponse.close();
	runner.iso.kill(priority: Isolate.beforeNextEvent);

	Tracer.marker( 'main', 'isoUpdate | finished | reply status: ${reply.status}' );
}
