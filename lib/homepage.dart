
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
// ==================================================
import '/services/tracer.dart';
import '/services/console.dart';
// ==================================================
import '/database/vault.dart';
import '/database/vaultService.dart';
// ==================================================
import '/main.dart';
// ==================================================


// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
class HomePage extends ConsumerStatefulWidget  {

	// ==================================================
	const HomePage({super.key});

	// ==================================================
	@override
	HomePageState createState() => HomePageState();
}

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
class HomePageState extends ConsumerState<HomePage> {
	final Console console = Console();

	// ==================================================
	Future<void> isoIncrement( Vault source ) async {
		source.count++;

		await isoUpdate( count: source.count );
		console.write('isolate | ++ | ID: ${source.id} | ${source.count}');
	}

	// ==================================================
	Future<void> isoDecrement( Vault source ) async {
		source.count--;

		await isoUpdate( count: source.count );
		console.write('isolate | -- | ID: ${source.id} | ${source.count}');
	}

	// ==================================================
	Future<void> directIncrement( Vault source ) async {
		Vault vault = source.copyWith(
			count: ++source.count
		);

		Isar isar = ref.watch(isarProvider);
		await isar.writeTxn( () async { isar.vaults.put( vault ); } );

		console.write('direct  | ++ | ID: ${vault.id} | ${vault.count}');
	}

	// ==================================================
	@override
	Widget build(BuildContext context) {
		final AsyncValue vault = ref.watch(vaultServiceProvider);

		return vault.when(
			loading: () => const Center(child: CircularProgressIndicator())
			, error: (err, stack) => Center(child: Text('Error: $err'))
			, data: ( vault ){

				Tracer.marker( 'homepage', 'builder | ID: ${vault.id} | ${vault.count}' );

				return Scaffold(
					appBar: AppBar(
						backgroundColor: Theme.of(context).colorScheme.inversePrimary
						, title: Text('Demo - Isar, Riverpod & Isolates')
					)
					, backgroundColor: Colors.blueGrey.shade100
					, body: Center(
						child: Column(
							mainAxisAlignment: MainAxisAlignment.center
							, crossAxisAlignment: CrossAxisAlignment.center
							, spacing: 20
							, children: <Widget>[
								const Text('Counter')
								, Text(
									'${vault.count}'
									, style: TextStyle( color: Colors.red, fontSize: 22 )
								)
								, ElevatedButton(
									onPressed: () => isoIncrement( vault )
									, child: Text('Isolate Increment')
								)
								, ElevatedButton(
									onPressed: () => isoDecrement( vault )
									, child: Text('Isolate Decrement')
								)
								, ElevatedButton(
									onPressed: () => directIncrement( vault )
									, child: Text('Direct Increment')
								)
								, console
							]
						)
					)
				);
			}
		);
	}
}