// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:text_pagination/text_pagination.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String rawText = '';
  bool isDone = false;
  int currentPage = 0;
  double fontSize = 26.0;

  Future<void> _incrementCounter() async {
    final AssetBundle assetBundle = DefaultAssetBundle.of(context);
    final MediaQueryData mediaQuery = MediaQuery.of(context);
    final double padding =
        mediaQuery.padding.top + mediaQuery.padding.bottom + 204.0;
    final double height = mediaQuery.size.height - padding;
    final double width = mediaQuery.size.width;
    final TextScaler textScaler = mediaQuery.textScaler;

    rawText = await assetBundle.loadString('assets/Lorem ipsum.txt');
    if (!mounted) {
      return;
    }

    setState(() {
      currentPage = 0;
      isDone = Pagination.setPage(
        rawText,
        height,
        width,
        'Roboto',
        fontSize,
        3.0,
        1.5,
        textScaler: textScaler,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: isDone
                  ? Text(
                      Pagination.pageText(currentPage),
                      style: TextStyle(
                          fontSize: fontSize, letterSpacing: 3.0, height: 1.5),
                    )
                  : Text(
                      'Loading...',
                      style: TextStyle(
                          fontSize: fontSize, letterSpacing: 3.0, height: 1.5),
                    ),
            ),
          ),
          BottomAppBar(
            child: Row(
              children: [
                IconButton(
                    icon: Icon(
                      Icons.font_download,
                      size: 24,
                    ),
                    onPressed: () {
                      final TextScaler textScaler =
                          MediaQuery.textScalerOf(context);
                      setState(() {
                        fontSize = 26.0;
                        isDone = Pagination.setStyle(
                          'Roboto',
                          fontSize,
                          3.0,
                          1.5,
                          textScaler: textScaler,
                        );
                        final int pageLen = Pagination.pageLength();
                        currentPage =
                            pageLen == 0 ? 0 : currentPage.clamp(0, pageLen - 1);
                      });
                    }),
                IconButton(
                    icon: Icon(
                      Icons.font_download,
                      size: 32,
                    ),
                    onPressed: () {
                      final TextScaler textScaler =
                          MediaQuery.textScalerOf(context);
                      setState(() {
                        fontSize = 32.0;
                        isDone = Pagination.setStyle(
                          'Roboto',
                          fontSize,
                          3.0,
                          1.5,
                          textScaler: textScaler,
                        );
                        final int pageLen = Pagination.pageLength();
                        currentPage =
                            pageLen == 0 ? 0 : currentPage.clamp(0, pageLen - 1);
                      });
                    }),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        unselectedItemColor: Colors.grey,
        selectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (index) {
          setState(() {
            switch (index) {
              case 0:
                currentPage = 0;
                break;
              case 1:
                if (currentPage > 0) currentPage--;
                break;
              case 2:
                if (currentPage < Pagination.pageLength() - 1) currentPage++;
                break;
              case 3:
                final int lastPage = Pagination.pageLength() - 1;
                currentPage = lastPage < 0 ? 0 : lastPage;
            }
          });
        },
        items: [
          BottomNavigationBarItem(
            label: '',
            icon: Icon(Icons.first_page),
          ),
          BottomNavigationBarItem(
            label: '',
            icon: Icon(Icons.navigate_before),
          ),
          BottomNavigationBarItem(
            label: '',
            icon: Icon(Icons.navigate_next),
          ),
          BottomNavigationBarItem(
            label: '',
            icon: Icon(Icons.last_page),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: Icon(Icons.add),
      ),
    );
  }
}
