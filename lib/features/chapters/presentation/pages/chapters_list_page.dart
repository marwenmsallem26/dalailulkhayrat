import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/chapters_bloc.dart';
import '../bloc/chapters_event.dart';
import '../bloc/chapters_state.dart';
import '../../reader/presentation/chapter_page.dart';

class ChaptersListPage extends StatelessWidget {
  const ChaptersListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('دلائل الخيرات', style: TextStyle(fontFamily: 'Rabat')),
        centerTitle: true,
      ),
      body: BlocBuilder<ChaptersBloc, ChaptersState>(
        builder: (context, state) {
          if (state is ChaptersInitial) {
            context.read<ChaptersBloc>().add(LoadChaptersEvent());
            return const Center(child: CircularProgressIndicator());
          } else if (state is ChaptersLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ChaptersLoaded) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: ListView(
                children: [
                  if (state.hizbOfTheDay.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'حزب اليوم',
                        style: TextStyle(
                          fontFamily: 'Rabat',
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ...state.hizbOfTheDay.map((chapter) => ListTile(
                          leading: CircleAvatar(child: Text('${chapter.number}')),
                          title: Text(chapter.title, style: const TextStyle(fontFamily: 'Rabat', fontSize: 20)),
                          subtitle: Text(chapter.excerpt, style: const TextStyle(fontFamily: 'Rabat')),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChapterPage(chapter: chapter),
                            ),
                          ),
                        )),
                    const Divider(),
                  ],
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'جميع الأبواب',
                      style: TextStyle(
                        fontFamily: 'Rabat',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ...state.chapters.map((chapter) => ListTile(
                        leading: CircleAvatar(child: Text('${chapter.number}')),
                        title: Text(chapter.title, style: const TextStyle(fontFamily: 'Rabat', fontSize: 18)),
                        subtitle: Text(chapter.excerpt, style: const TextStyle(fontFamily: 'Rabat')),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChapterPage(chapter: chapter),
                          ),
                        ),
                      )),
                ],
              ),
            );
          } else if (state is ChaptersError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
