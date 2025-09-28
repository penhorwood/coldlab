import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
// ==================================================

//===========================================================================
class Console extends ConsumerWidget {
	static Console? _instance;
	final TextEditingController _messageController = TextEditingController();
	final ScrollController scrollController = ScrollController();

	//===================================================
	Console._();

	//===================================================
	factory Console(){
		_instance ??= Console._();
		return _instance!;
	}

	//===================================================
	void dispose() {
		_messageController.dispose();
	}

	//===================================================
	void write( String message ) {
		DateTime now = DateTime.now();
		String time = DateFormat('HH:mm:ss').format(now);
		String update = '$time - $message';

		if( _messageController.text.isNotEmpty ){
			_messageController.text = '${_messageController.text}\n$update';
		} else {
			_messageController.text = update;
		}
	}

	//===================================================
	void clear() {
		_messageController.clear();
	}

	//===================================================
	TextEditingController getController() {
		return _messageController;
	}

	// ==================================================
	@override
	Widget build(BuildContext context, WidgetRef ref) {
		return ConstrainedBox(
			constraints: BoxConstraints.tightFor( height: MediaQuery.of(context).size.height/2 )
			, child: Container(
				margin: const EdgeInsets.all(10)
				, padding: const EdgeInsets.all(5)
				, decoration: BoxDecoration(
					border: Border.all(color: Colors.black)
				)
				, child: Scrollbar(
					controller: scrollController
					, interactive: true
					, child: TextField(
						readOnly: true
						, enableInteractiveSelection: false
						, maxLines: 30
						, onTap: () => clear()
						, style: GoogleFonts.getFont(
							'Roboto Mono'
							, color: Colors.black
							, fontSize: 10
						)
						, controller: _messageController
						, scrollController: scrollController
						, decoration: InputDecoration(
							hintText: "console messages"
							, filled: true
							, fillColor: Colors.white
						)
					)
				)
			)
		);
	}
}
