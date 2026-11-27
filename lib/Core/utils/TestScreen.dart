import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:islamic/Asmaallah/presentation/manager/asma_allah_bloc.dart';
import 'package:islamic/Core/servies/services_locator.dart';

class AsmaAllahScreen1 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<AsmaAllahBloc>(),
      child: Scaffold(
        body: BlocBuilder<AsmaAllahBloc, AsmaAllahState>(
          builder: (context, state) {
            return MaterialButton(
              onPressed: () {
                print(state.tasbih);
              },
              child: Icon(Icons.add),
            );
          },
        ),
      ),
    );
  }
}