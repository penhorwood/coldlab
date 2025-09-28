import 'dart:async';
import 'dart:ui';
import 'dart:isolate';
// ==================================================
import 'package:flutter/services.dart';         // home of BackgroundIsolateBinaryMessenger
import 'package:isar/isar.dart';
// ==================================================
import '/services/initialization.dart';
import '/services/processor.dart';
// ==================================================

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
Future<ISORunner> isoGenerator( String name ) async {

	final Map start = {};
	final ReceivePort initPort = ReceivePort();

	start['caller'] = initPort.sendPort;
	start['rootToken'] = RootIsolateToken.instance!;

	final Isolate iso = await Isolate.spawn(
		connector
		, start
		, paused: false
		, errorsAreFatal: true
		, debugName: name
	);

	final SendPort isoConnect = await initPort.first;
	initPort.close();

	ISORunner runner = ISORunner( iso, isoConnect );
	return runner;
}

// connector ========================================================
// set isolate entry point and command processor
@pragma('vm:entry-point')
Future<void> connector(Map start) async {

	final ReceivePort receiver = ReceivePort();
	start['caller'].send( receiver.sendPort );

	BackgroundIsolateBinaryMessenger.ensureInitialized( start['rootToken'] );
	DartPluginRegistrant.ensureInitialized();

	final Initialization initializer = Initialization();
	Map primed = await initializer.isoPrimer();

	final Isar isar = primed['isar'];
	final Processor processor = Processor( isar );

	var packet = await receiver.first;  // packet from isoUpdate
	packet as ISOPacket;
	final ISOReply reply = await processor.runner( packet.count );
	packet.port.send( reply ); 			// send reply back to isoUpdate

	receiver.close();
}

// IsoRunner ========================================================
class ISORunner {
	final SendPort isoConnect;
	final Isolate iso;

	ISORunner( this.iso, this.isoConnect );
}

// ISOPacket ==============================================
// This is the input object to the isolate.  Add any objects
// you want to send into the isolate in this class
class ISOPacket {
	final SendPort port;
	final int count;

	ISOPacket( this.port, this.count );
}

// ISOReply ===============================================
// This is the output object from the isolate.  Add any objects
// you want processor.runner to send back from the isolate
class ISOReply {
	final bool status;

	ISOReply({
		this.status = false
	});
}