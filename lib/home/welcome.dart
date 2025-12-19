import 'dart:convert';

import 'package:example/common/header.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});

  @override
  State<StatefulWidget> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  bool _loading = false;
  Position? _location;

  @override
  void initState() {
    super.initState();
    _loading = true;
    _getLocation().then((position) {
      _location = position;
      debugPrint(position.toString());
      //_load(position.latitude.toString(), position.longitude.toString());
      setState(() {
        _location = position;
        _loading = false;
      });
    });
  }

  Future<List<dynamic>> _load(String lat, String lon) async {
    final response = await http
        .get(
          Uri.https('api.met.no', 'weatherapi/locationforecast/2.0/compact', {
            'lat': lat,
            'lon': lon,
          }),
          headers: {'User-Agent': 'MyApp/1.0 (ylari.ainjarv@gmail.com)'},
        );
        if (response.statusCode != 200) {
          throw Exception('HTTP error ${response.statusCode}');
        }
        final data = jsonDecode(response.body);
        return data ['properties']['timeseries'];
  }

  Future<Position> _getLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location not available');
    }
    return await GeolocatorPlatform.instance.getCurrentPosition();
  }

  @override
  Widget build(BuildContext context) {
    return _loading 
        ? Center(child: CircularProgressIndicator()) 
        : Scaffold(
          appBar: Header(title: 'Avaleht'),
          body: FutureBuilder(
            future: _load(
              _location!.latitude.toString(), 
              _location!.longitude.toString()
            ), 
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return ListView.builder(itemBuilder: ListTile());
             }
             if (snapshot.hasError) {
                return Center(child: Text('Error ${snapshot.error}'));
              }
              final items = snapshot.data as ListTile<dynamic>;
              return ListView.builder(
                itemCount: items.length,
                itemBuilder:  (context, index) {
                  final item = items[index];
                  return ListTile(leading: Text('${index+1}'))
                }
              );
            },
          ),
        );
        
  }
}
