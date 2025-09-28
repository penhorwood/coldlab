import 'dart:isolate';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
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
	Map primed = await initializer.primer();
	Isar isar = primed['isar'];

	final ProviderContainer container = ProviderContainer(
		overrides: [
			isarProvider.overrideWith( (ref){return isar;} )
		]
	);

	runApp(
		UncontrolledProviderScope(
			container: container
			, child: const MyApp()
		)
	);
}

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
class MyApp extends StatelessWidget {
	const MyApp({super.key});

	// This widget is the root of your application.
	@override
	Widget build(BuildContext context) {
		return MaterialApp(
			title: 'Flutter Demo'
			, theme: ThemeData(
				 colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrangeAccent)
			)
			, home: const HomePage(title: 'Deme Counter')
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
