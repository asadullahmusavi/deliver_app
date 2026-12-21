import 'dart:async';
import 'dart:convert';

import 'package:delivery_portal/features/masar_ai/data/ollama_chat.dart';
import 'package:delivery_portal/features/masar_ai/presentation/chat_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response answer(String text)=>http.Response.bytes(utf8.encode(jsonEncode({
  'done':true,'message':{'content':text}
})),200);

void main(){
  test('Local API receives limited context and Arabic without portal credentials',()async{
    final api=OllamaChat(client:MockClient((request)async{
      expect(request.url.toString(),'http://127.0.0.1:11434/api/chat');
      expect(request.headers.containsKey('Authorization'),isFalse);
      final body=jsonDecode(utf8.decode(request.bodyBytes));
      final messages=body['messages'] as List;
      expect(messages.first['role'],'system');
      expect(messages.first['content'],contains('1.700 OMR'));
      expect(messages.last['content'],'إلى صور');
      expect(messages[messages.length-2]['content'],'answer4');
      expect(messages.any((m)=>m['content']=='question1'),isFalse);
      return answer('مسودة إلى صور');
    }));
    addTearDown(api.close);
    expect(await api.reply('إلى صور',[for(int i=0;i<5;i++) ChatTurn('question$i','answer$i')],arabic:true),'مسودة إلى صور');
  });

  test('Prevent duplicate requests, retry missing model and clear context',()async{
    var requests=0;
    final controller=ChatController(OllamaChat(client:MockClient((_)async{
      if(++requests==1) return http.Response('{}',404);
      return answer('A draft');
    })));
    addTearDown(controller.dispose);
    final first=controller.send('Books',arabic:false);
    await controller.send('Extra',arabic:false);
    await first;
    expect(requests,1);
    expect(controller.problem,ChatProblem.missingModel);
    expect(controller.turns,isEmpty);
    await controller.send('Books',arabic:false);
    expect(controller.turns.single.answer,'A draft');
    controller.clear();
    expect(controller.turns,isEmpty);
    expect(controller.pending,isNull);
  });

  test('Reject malformed replies and avoid late notifications',()async{
    final api=OllamaChat(client:MockClient((_)async=>http.Response('bad',200)));
    addTearDown(api.close);
    await expectLater(api.reply('a',[],arabic:false),throwsA(ChatProblem.invalid));
    final pending=Completer<http.Response>();
    final controller=ChatController(OllamaChat(client:MockClient((_)=>pending.future)));
    final task=controller.send('test',arabic:false);
    controller.dispose();
    pending.complete(answer('late'));
    await task;
    expect(controller.turns,isEmpty);
  });
}
