import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
void main()=>runApp(const HenrycoApp());
class HenrycoApp extends StatelessWidget{const HenrycoApp({super.key});
@override Widget build(BuildContext c)=>MaterialApp(debugShowCheckedModeBanner:false,title:'Henryco',theme:ThemeData.dark(useMaterial3:true).copyWith(scaffoldBackgroundColor:const Color(0xFF05081A)),home:const Home());}
class Game{final String name,genre,size,platform,cover;const Game(this.name,this.genre,this.size,this.platform,[this.cover='']);}
const ps1Names=['Tekken 3','Tekken 2','Crash Bandicoot','Crash Bandicoot 2 - Cortex Strikes Back','Crash Team Racing','Gran Turismo','Gran Turismo 2','Resident Evil','Resident Evil 2','Resident Evil 3 - Nemesis','Final Fantasy VII','Final Fantasy VIII','Final Fantasy IX','Metal Gear Solid','Spyro the Dragon','Spyro 2 - Ripto\'s Rage!','Tomb Raider','Tomb Raider II','Silent Hill','Dino Crisis','Driver','Driver 2','Need for Speed III - Hot Pursuit','Ridge Racer Type 4','Street Fighter Alpha 3','Mortal Kombat Trilogy','WWF SmackDown!','WWF SmackDown! 2 - Know Your Role','Tony Hawk\'s Pro Skater 2','Syphon Filter','Medal of Honor','Castlevania - Symphony of the Night','Chrono Cross','Xenogears','Parasite Eve','Twisted Metal 2','Ace Combat 3 - Electrosphere','Soul Blade'];
const ps2Names=['Grand Theft Auto III','Grand Theft Auto - Vice City','Grand Theft Auto - San Andreas','Grand Theft Auto - Liberty City Stories','God of War','God of War II','Tekken 4','Tekken 5','Need for Speed - Underground','Need for Speed - Underground 2','Need for Speed - Most Wanted','Need for Speed - Carbon','Dragon Ball Z - Budokai 3','Dragon Ball Z - Budokai Tenkaichi 3','Resident Evil 4','Resident Evil - Code - Veronica X','Shadow of the Colossus','ICO','Devil May Cry','Devil May Cry 3 - Dante\'s Awakening','Metal Gear Solid 2 - Sons of Liberty','Metal Gear Solid 3 - Snake Eater','Final Fantasy X','Final Fantasy XII','Kingdom Hearts','Kingdom Hearts II','Gran Turismo 3 - A-spec','Gran Turismo 4','WWE SmackDown! vs. Raw','WWE SmackDown! - Here Comes the Pain','Mortal Kombat - Deception','Prince of Persia - The Sands of Time','Prince of Persia - Warrior Within','Silent Hill 2','Silent Hill 3','Bully','Black','Burnout 3 - Takedown','FIFA 07','Pro Evolution Soccer 6','EA Sports Cricket 07'];
String genreOf(String n){n=n.toLowerCase();
if(n.contains('tekken')||n.contains('street')||n.contains('mortal')||n.contains('smack')||n.contains('wwe')||n.contains('wwf')||n.contains('soul')||n.contains('dragon ball'))return'Fighting';
if(n.contains('gran')||n.contains('need for speed')||n.contains('ridge')||n.contains('crash team')||n.contains('burnout')||n.contains('driver'))return'Racing';
if(n.contains('resident')||n.contains('silent')||n.contains('dino')||n.contains('parasite'))return'Horror';
if(n.contains('final')||n.contains('chrono')||n.contains('xeno')||n.contains('kingdom'))return'RPG';
if(n.contains('fifa')||n.contains('soccer')||n.contains('cricket')||n.contains('tony'))return'Sports';
return'Action';}
List<Game> games(bool isPs2)=>(isPs2?ps2Names:ps1Names).asMap().entries.map((e)=>Game(e.value,genreOf(e.value),isPs2?'${(1.2+e.key%40/10).toStringAsFixed(1)} GB':'${250+e.key*13%450} MB',isPs2?'PS2':'PS1')).toList();
final imported=<String,String>{};
String coverUrl(Game g){final repo=g.platform=='PS2'?'Sony_-_PlayStation_2':'Sony_-_PlayStation';
final file=g.cover.isNotEmpty?g.cover:'${g.name} (USA).png';
return 'https://raw.githubusercontent.com/libretro-thumbnails/$repo/master/Named_Boxarts/${Uri.encodeComponent(file)}';}
final tapPlayer=AudioPlayer();
void playTap(){try{tapPlayer.stop();tapPlayer.play(AssetSource('tap.mp3'));}catch(e){}}
final _normCache=<String,String>{};
String _norm(String x)=>_normCache.putIfAbsent(x,()=>x.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'),''));
bool matchGame(String name,String q){
final n=_norm(name),s=_norm(q);
if(s.isEmpty)return true;
if(n.contains(s))return true;
final initials=_normCache.putIfAbsent('i'+name,()=>name.toLowerCase().split(RegExp(r'[^a-z0-9]+')).where((w)=>w.isNotEmpty).map((w)=>w[0]).join());
if(initials.contains(s))return true;
int i=0;for(int j=0;j<n.length&&i<s.length;j++){if(n[j]==s[i])i++;}
return i==s.length&&s.length>=3;
}
class Glossy extends StatefulWidget{final Widget child;final VoidCallback? onTap;final List<Color> colors;final double radius;final bool premium;
const Glossy({super.key,required this.child,this.onTap,this.colors=const[Color(0xFF8B2FF7),Color(0xFF3D00B8)],this.radius=18,this.premium=false});
@override State<Glossy> createState()=>_Glossy();}
class _Glossy extends State<Glossy>{bool down=false;
@override Widget build(BuildContext c)=>GestureDetector(onTapDown:(_){playTap();setState(()=>down=true);},onTapUp:(_){setState(()=>down=false);widget.onTap?.call();},onTapCancel:()=>setState(()=>down=false),
child:AnimatedScale(scale: down ? 0.90 : 1.0,duration:const Duration(milliseconds:160),curve:Curves.easeOutBack,
child:Container(decoration:BoxDecoration(borderRadius:BorderRadius.circular(widget.radius),
gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:widget.premium?const[Color(0xD9000000),Color(0x59000000)]:widget.colors),
border:Border.all(color:widget.premium?Colors.white:Colors.white38,width:widget.premium?1.8:1.2),
boxShadow:[BoxShadow(color:(widget.premium?Colors.white:widget.colors.first).withOpacity(down?0.15:0.45),blurRadius:down?8:22,offset:const Offset(0,6))]),
child:Stack(children:[Positioned(top:0,left:0,right:0,height:36,child:Container(decoration:BoxDecoration(borderRadius:BorderRadius.vertical(top:Radius.circular(widget.radius)),gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.white54,Colors.transparent])))),
Padding(padding:const EdgeInsets.symmetric(horizontal:14,vertical:13),child:widget.child)]))));}
class Cover extends StatelessWidget{final Game g;final double h;const Cover(this.g,{super.key,this.h=210});
@override Widget build(BuildContext c){final hue=(g.name.hashCode.abs()%360).toDouble();
return ClipRRect(borderRadius:BorderRadius.circular(16),child:Stack(children:[
Container(height:h,width:double.infinity,decoration:BoxDecoration(gradient:LinearGradient(colors:[HSLColor.fromAHSL(1,hue,.85,.3).toColor(),Colors.black])),
child:Center(child:Padding(padding:const EdgeInsets.all(10),child:Text(g.name.toUpperCase(),textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:18))))),
Image.network(coverUrl(g),height:h,width:double.infinity,fit:BoxFit.cover,cacheWidth:320,
loadingBuilder:(c,w,p)=>p==null?w:Container(height:h,color:Colors.black26,child:const Center(child:CircularProgressIndicator(color:Colors.purpleAccent))),
errorBuilder:(c,e,s)=>const SizedBox.shrink()),
Positioned(top:0,left:0,right:0,child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),color:Colors.black54,
child:Text(g.platform=='PS2'?'PlayStation 2':'PlayStation',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:12))))]));}}
class Home extends StatefulWidget{const Home({super.key});@override State<Home> createState()=>_Home();}
class _Home extends State<Home>{bool ps2=false;String q='',genre='All';int show=60;Timer? deb;
List<Game> allPs1=[],allPs2=[];bool loading=true;
@override void initState(){super.initState();loadAll();}
Future<void> loadAll()async{try{
final raw=await rootBundle.loadString('assets/games.json');
final data=jsonDecode(raw) as Map<String,dynamic>;
List<Game> parse(String k,String p)=>(data[k] as List).map((e)=>Game(e['name'],genreOf(e['name']),p=='PS2'?'PS2 Game':'PS1 Game',p,e['cover'])).toList();
if(mounted)setState((){allPs1=parse('ps1','PS1');allPs2=parse('ps2','PS2');loading=false;});
}catch(e){if(mounted)setState(()=>loading=false);}}
@override Widget build(BuildContext c){var source=ps2?(allPs2.isEmpty?games(true):allPs2):(allPs1.isEmpty?games(false):allPs1);var list=source.where((g)=>matchGame(g.name,q)&&(genre=='All'||g.genre==genre)).toList();if(q.isNotEmpty)list.sort((a,b)=>a.name.length.compareTo(b.name.length));
return Scaffold(body:Container(decoration:const BoxDecoration(gradient:RadialGradient(center:Alignment.topRight,radius:1.6,colors:[Color(0xFF4A0E8F),Color(0xFF160B3D),Color(0xFF05081A)],stops:[0,0.55,1])),
child:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
Row(children:[Container(width:56,height:56,decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),gradient:const LinearGradient(colors:[Color(0xFFB44DFF),Color(0xFF12002E)]),border:Border.all(color:Colors.purpleAccent,width:2),boxShadow:const[BoxShadow(color:Colors.purple,blurRadius:16)]),
child:const Center(child:Text('HC',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900,fontStyle:FontStyle.italic)))),
const SizedBox(width:12),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('HENRYCO',style:TextStyle(fontSize:27,fontWeight:FontWeight.w900,letterSpacing:2)),Text('GAME LAUNCHER',style:TextStyle(letterSpacing:4,color:Colors.white60,fontSize:10))])),
Glossy(radius:16,onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const SettingsPage())),child:const Icon(Icons.settings,color:Colors.white))]),
const SizedBox(height:8),Text('✓ ${imported.length} games ready',style:const TextStyle(color:Colors.greenAccent)),
const SizedBox(height:14),
Container(decoration:BoxDecoration(color:Colors.white10,borderRadius:BorderRadius.circular(22),border:Border.all(color:Colors.white24)),padding:const EdgeInsets.all(6),
child:Row(children:[tab(false),tab(true)])),
const SizedBox(height:14),
TextField(onChanged:(v){deb?.cancel();deb=Timer(const Duration(milliseconds:250),(){if(mounted)setState((){q=v;show=60;});});},decoration:InputDecoration(hintText:'Search ${ps2?'PS2':'PS1'} games...',prefixIcon:const Icon(Icons.search),filled:true,fillColor:Colors.white10,border:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:BorderSide.none))),
const SizedBox(height:12),
SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:['All','Action','Racing','Fighting','Horror','RPG','Sports'].map((g)=>Padding(padding:const EdgeInsets.only(right:8),
child:Glossy(radius:24,colors:genre==g?const[Color(0xFFB44DFF),Color(0xFF00B4FF)]:const[Color(0xFF232946),Color(0xFF10142E)],onTap:()=>setState(()=>genre=g),
child:Text(g,style:TextStyle(fontWeight:FontWeight.bold,color:genre==g?Colors.white:Colors.white70))))).toList())),
const SizedBox(height:16),
Text(loading?'Loading all games...':'${ps2?'PS2':'PS1'} Games  •  ${list.length}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900)),
const SizedBox(height:12),
GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:list.length<=show?list.length:show,
gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:14,mainAxisSpacing:18,childAspectRatio:.58),
itemBuilder:(c,i){final g=list[i];final ready=imported.containsKey(g.platform+g.name);
return InkWell(onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>Detail(g))).then((_)=>setState((){})),
child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Cover(g),
const SizedBox(height:8),Text(g.name,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:15)),
Text('${g.size}  •  ${g.genre}',style:const TextStyle(color:Colors.white60,fontSize:12)),
if(ready)const Text('✓ Ready to Play',style:TextStyle(color:Colors.greenAccent,fontSize:12))]));})

const SizedBox(height:20),
if(list.length>show)Glossy(radius:18,onTap:()=>setState(()=>show+=120),child:Text('LOAD MORE GAMES  (${list.length-show} left)',textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:16,color:Colors.white))),
const SizedBox(height:30),
]))));}
Widget tab(bool v)=>Expanded(child:Padding(padding:const EdgeInsets.all(2),
child:Glossy(radius:18,colors:ps2==v?const[Color(0xFFB44DFF),Color(0xFF00B4FF)]:const[Color(0xFF141A3D),Color(0xFF0A0F2A)],onTap:()=>setState((){ps2=v;show=60;q='';genre='All';}),
child:Column(children:[Text(v?'◎ PS2':'◎ PS1',textAlign:TextAlign.center,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900)),Text(v?'NEXT GEN GAMES':'CLASSIC GAMES',textAlign:TextAlign.center,style:const TextStyle(fontSize:9,letterSpacing:2))]))));}
class SettingsPage extends StatelessWidget{const SettingsPage({super.key});
@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Settings'),backgroundColor:Colors.transparent),
body:ListView(padding:const EdgeInsets.all(20),children:[
const Text('Games',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Colors.white)),
const SizedBox(height:12),
Glossy(onTap:()=>showDialog(context:c,builder:(_)=>AlertDialog(title:const Text('PS1 Games'),content:const Text('Open the PS1 tab on Home, select a game, then tap ADD GAME FILE and choose the .zip game file. Then tap PLAY GAME.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))])),child:const Row(children:[SizedBox(width:4),Text('PS1 GAMES',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Colors.white)),Spacer(),Icon(Icons.chevron_right,color:Colors.white)])),
const SizedBox(height:14),
Glossy(onTap:()=>showDialog(context:c,builder:(_)=>AlertDialog(title:const Text('PS2 Games'),content:const Text('Open the PS2 tab on Home, select a game, then tap ADD GAME FILE and choose the .chd or .iso game file. Then tap PLAY GAME. On the next screen tap Choose File and select the same file again to start.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))])),child:const Row(children:[SizedBox(width:4),Text('PS2 GAMES',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Colors.white)),Spacer(),Icon(Icons.chevron_right,color:Colors.white)])),
const SizedBox(height:24),
Glossy(onTap:()=>showDialog(context:c,builder:(_)=>AlertDialog(title:const Text('About Henryco'),
content:const Text('Developer: Henryco\nInstagram: @yoharryco\n\nPS1 & PS2 Game Launcher\nVersion 2.0'),
actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))])),
child:const Row(children:[Icon(Icons.info,color:Colors.white),SizedBox(width:12),Text('About',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:Colors.white)),Spacer(),Icon(Icons.chevron_right,color:Colors.white)])),
const SizedBox(height:16),
Glossy(colors:const[Color(0xFFFF2E9A),Color(0xFF7B2FF7),Color(0xFFFF8A00)],
onTap:()=>launchUrl(Uri.parse('https://www.instagram.com/yoharryco'),mode:LaunchMode.externalApplication),
child:const Row(children:[Icon(Icons.camera_alt,color:Colors.white),SizedBox(width:12),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Instagram',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:Colors.white)),Text('@yoharryco',style:TextStyle(color:Colors.white70))]),Spacer(),Icon(Icons.open_in_new,color:Colors.white)])),
const SizedBox(height:24),const Text('Developer',style:TextStyle(color:Colors.white60)),const Text('Henryco (@yoharryco)',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold))]));}
class Detail extends StatefulWidget{final Game g;const Detail(this.g,{super.key});@override State<Detail> createState()=>_Detail();}
class _Detail extends State<Detail>{bool busy=false;bool get ready=>imported.containsKey(widget.g.platform+widget.g.name);
Future<void> pick()async{setState(()=>busy=true);
final r=await FilePicker.pickFiles(type:FileType.any);
if(r.isNotEmpty&&r.single.path!=null){imported[widget.g.platform+widget.g.name]=r.single.path!;}
if(mounted)setState(()=>busy=false);}
@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(backgroundColor:Colors.transparent,title:Text(widget.g.name)),
body:ListView(padding:const EdgeInsets.all(20),children:[Cover(widget.g,h:400),const SizedBox(height:20),
Text(widget.g.name,style:const TextStyle(fontSize:30,fontWeight:FontWeight.w900)),
Text('${widget.g.platform}  •  ${widget.g.genre}  •  ${widget.g.size}',style:const TextStyle(color:Colors.white60,fontSize:16)),
if(ready)Padding(padding:const EdgeInsets.only(top:10),child:Text('File: ${imported[widget.g.platform+widget.g.name]}',style:const TextStyle(color:Colors.greenAccent,fontSize:12))),
const SizedBox(height:24),
Glossy(radius:20,premium:true,colors:ready?const[Color(0xFF00E676),Color(0xFF008A3D)]:const[Color(0xFFB44DFF),Color(0xFF00B4FF)],
onTap:busy?null:(ready?()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>Play(widget.g))):pick),
child:Center(child:Text(busy?'OPENING...':ready?'PLAY GAME':'ADD GAME FILE',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:Colors.white)))),
const SizedBox(height:12),
const Text('Select your game file. PS1: select the .zip file. PS2: select the .chd or .iso file. The file stays on your phone. After adding it, tap PLAY GAME.',style:TextStyle(color:Colors.white60))]));}
class Play extends StatefulWidget{final Game g;const Play(this.g,{super.key});@override State<Play> createState()=>_Play();}
class _Play extends State<Play>{WebViewController? ctrl;HttpServer? server;
@override void initState(){super.initState();
SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft,DeviceOrientation.landscapeRight]);
SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
start();}
Future<void> start()async{
if(widget.g.platform=='PS2'){
server=await HttpServer.bind(InternetAddress.loopbackIPv4,0);
final port=server!.port;
server!.listen((req)async{
try{
final client=HttpClient();
final path=req.uri.path=='/'?'/index.html':req.uri.path;
final r=await client.getUrl(Uri.parse('https://playjs.purei.org$path'));
final resp=await r.close();
req.response.statusCode=resp.statusCode;
req.response.headers.set('Cross-Origin-Opener-Policy','same-origin');
req.response.headers.set('Cross-Origin-Embedder-Policy','require-corp');
req.response.headers.set('Cross-Origin-Resource-Policy','cross-origin');
final ct=resp.headers.contentType;if(ct!=null)req.response.headers.contentType=ct;
await req.response.addStream(resp);await req.response.close();client.close();
}catch(e){try{req.response.statusCode=500;req.response.write('Engine load failed. Check internet.');await req.response.close();}catch(_){}}
});
ctrl=WebViewController()..setJavaScriptMode(JavaScriptMode.unrestricted)..setBackgroundColor(const Color(0xFF1A1A2E))
..setNavigationDelegate(NavigationDelegate(onPageFinished:(_){ctrl?.runJavaScript('(function(){var m=document.createElement("meta");m.name="viewport";m.content="width=device-width,initial-scale=1";document.head.appendChild(m);var st=document.createElement("style");st.textContent="html,body{background:#1a1a2e!important;color:#fff!important;margin:0;padding:8px}canvas{max-width:100vw!important;max-height:100vh!important}a{color:#b44dff!important;font-size:18px}button,input{font-size:18px!important;padding:10px!important}";document.head.appendChild(st);})();');ctrl?.runJavaScript('(function(){if(document.getElementById("pad"))return;var d=document.createElement("div");d.innerHTML="<div id=\"pad\"><div class=\"btn\" id=\"bmenu\">&#8942;</div><div class=\"btn sh\" data-b=\"10\" id=\"bl1\">L1</div><div class=\"btn sh\" data-b=\"12\" id=\"bl2\">L2</div><div class=\"btn sh\" data-b=\"11\" id=\"br1\">R1</div><div class=\"btn sh\" data-b=\"13\" id=\"br2\">R2</div><div class=\"btn dp\" data-b=\"4\" id=\"du\">&#9650;</div><div class=\"btn dp\" data-b=\"5\" id=\"dd\">&#9660;</div><div class=\"btn dp\" data-b=\"6\" id=\"dl\">&#9664;</div><div class=\"btn dp\" data-b=\"7\" id=\"dr\">&#9654;</div><div class=\"btn ab\" data-b=\"9\" id=\"bt\">&#9651;</div><div class=\"btn ab\" data-b=\"0\" id=\"bb\">&#10005;</div><div class=\"btn ab\" data-b=\"1\" id=\"bl\">&#9633;</div><div class=\"btn ab\" data-b=\"8\" id=\"br\">&#9711;</div><div class=\"btn sm\" data-b=\"2\" id=\"bselect\">SELECT</div><div class=\"btn sm\" data-b=\"3\" id=\"bstart\">START</div><div id=\"stick\"><div id=\"nub\"></div></div></div>";document.body.appendChild(d.firstChild);var st=document.createElement("style");st.textContent=".ejs_virtualGamepad_parent{display:none!important}.ejs_bottom_bar{z-index:10002!important}#pad{position:fixed;inset:0;z-index:9998;pointer-events:none;font-family:sans-serif}.btn{position:absolute;pointer-events:auto;display:flex;align-items:center;justify-content:center;color:#fff;border:2px solid rgba(255,255,255,.75);background:rgba(0,0,0,.25);border-radius:50%;font-size:26px;user-select:none;-webkit-user-select:none;touch-action:none}.btn.on{background:rgba(255,255,255,.45)}#bmenu{right:186px;top:8px;width:52px;height:52px;font-size:32px;background:rgba(0,0,0,.6);z-index:10001}.dp{width:58px;height:58px;border-radius:14px;font-size:22px}#du{left:74px;bottom:170px}#dd{left:74px;bottom:56px}#dl{left:14px;bottom:113px}#dr{left:134px;bottom:113px}.ab{width:64px;height:64px}#bt{right:74px;bottom:196px}#bb{right:74px;bottom:70px}#bl{right:140px;bottom:133px}#br{right:8px;bottom:133px}.sm{width:74px;height:34px;border-radius:17px;font-size:12px;font-weight:bold}#bselect{left:38%;bottom:18px}#bstart{right:38%;bottom:18px}.sh{width:74px;height:40px;border-radius:14px;font-size:15px;font-weight:bold}#bl1{left:16px;top:14px}#bl2{left:100px;top:14px}#br1{right:16px;top:14px}#br2{right:100px;top:14px}#stick{position:absolute;right:190px;bottom:36px;width:110px;height:110px;border:2px solid rgba(255,255,255,.6);border-radius:50%;pointer-events:auto;touch-action:none;background:rgba(0,0,0,.2)}#nub{position:absolute;left:30px;top:30px;width:50px;height:50px;border-radius:50%;background:rgba(255,255,255,.35);border:2px solid rgba(255,255,255,.8)}";document.head.appendChild(st);var keys={"4":"ArrowUp","5":"ArrowDown","6":"ArrowLeft","7":"ArrowRight","9":"s","0":"z","1":"a","8":"x","2":"Backspace","3":"Enter","10":"1","12":"2","11":"8","13":"9"};function key(b,down){var k=keys[b];if(!k)return;var ev=new KeyboardEvent(down?"keydown":"keyup",{key:k,code:k,bubbles:true});document.dispatchEvent(ev);window.dispatchEvent(ev);}document.querySelectorAll(".btn[data-b]").forEach(function(el){var b=el.dataset.b;el.addEventListener("touchstart",function(e){e.preventDefault();el.classList.add("on");key(b,true);},{passive:false});el.addEventListener("touchend",function(e){e.preventDefault();el.classList.remove("on");key(b,false);},{passive:false});});var stick=document.getElementById("stick"),nub=document.getElementById("nub"),dirs={"4":0,"5":0,"6":0,"7":0};function setDir(b,v){if(dirs[b]!=v){dirs[b]=v;key(b,v==1);}}stick.addEventListener("touchmove",function(e){e.preventDefault();var t=e.touches[0],r=stick.getBoundingClientRect();var x=t.clientX-r.left-55,y=t.clientY-r.top-55;var m=Math.min(34,Math.hypot(x,y)),a=Math.atan2(y,x);nub.style.left=(30+Math.cos(a)*m)+"px";nub.style.top=(30+Math.sin(a)*m)+"px";setDir("6",x<-16?1:0);setDir("7",x>16?1:0);setDir("4",y<-16?1:0);setDir("5",y>16?1:0);},{passive:false});function stickEnd(){nub.style.left="30px";nub.style.top="30px";["4","5","6","7"].forEach(function(b){setDir(b,0);});}stick.addEventListener("touchend",stickEnd);stick.addEventListener("touchcancel",stickEnd);})();');}))
..loadRequest(Uri.parse('http://127.0.0.1:$port/'));
final p=ctrl!.platform;
if(p is AndroidWebViewController){p.setAllowFileAccess(true);p.setAllowContentAccess(true);p.setMediaPlaybackRequiresUserGesture(false);p.setMixedContentMode(MixedContentMode.alwaysAllow);p.setUserAgent('Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36');
p.setOnShowFileSelector((params)async{final r=await FilePicker.pickFiles(type:FileType.any);if(r.isNotEmpty&&r.single.path!=null){return [Uri.file(r.single.path!).toString()];}return [];});}
if(mounted)setState((){});
return;}
final path=imported[widget.g.platform+widget.g.name]??'';
final ext=path.contains('.')?path.split('.').last.toLowerCase():'bin';
server=await HttpServer.bind(InternetAddress.loopbackIPv4,0);
final port=server!.port;
server!.listen((req)async{
req.response.headers.set('Access-Control-Allow-Origin','*');
if(req.uri.path=='/game.$ext'){
final f=File(path);req.response.headers.contentType=ContentType.binary;
req.response.contentLength=await f.length();
await req.response.addStream(f.openRead());await req.response.close();
}else{
req.response.headers.contentType=ContentType.html;
req.response.write('<!DOCTYPE html><html><head><meta name="viewport" content="width=device-width,initial-scale=1,user-scalable=no"><style>html,body{margin:0;padding:0;background:#000;height:100%;color:#fff;font-family:sans-serif;overflow:hidden}#game{width:100%;height:100%}#msg{position:fixed;top:35%;left:0;width:100%;text-align:center;font-size:20px;z-index:9999;pointer-events:none;text-shadow:0 2px 8px #000}</style></head><body><div id="game"></div><div id="msg">Loading game engine...<br>Please wait 30 seconds</div><style>.ejs_virtualGamepad_parent{display:none!important}.ejs_bottom_bar{z-index:10002!important}#pad{position:fixed;inset:0;z-index:9998;pointer-events:none;font-family:sans-serif}.btn{position:absolute;pointer-events:auto;display:flex;align-items:center;justify-content:center;color:#fff;border:2px solid rgba(255,255,255,.75);background:rgba(0,0,0,.25);border-radius:50%;font-size:26px;user-select:none;-webkit-user-select:none;touch-action:none}.btn.on{background:rgba(255,255,255,.45)}#bmenu{right:186px;top:8px;width:52px;height:52px;font-size:32px;background:rgba(0,0,0,.6);z-index:10001}.dp{width:58px;height:58px;border-radius:14px;font-size:22px}#du{left:74px;bottom:170px}#dd{left:74px;bottom:56px}#dl{left:14px;bottom:113px}#dr{left:134px;bottom:113px}.ab{width:64px;height:64px}#bt{right:74px;bottom:196px}#bb{right:74px;bottom:70px}#bl{right:140px;bottom:133px}#br{right:8px;bottom:133px}.sm{width:74px;height:34px;border-radius:17px;font-size:12px;font-weight:bold}#bselect{left:38%;bottom:18px}#bstart{right:38%;bottom:18px}.sh{width:74px;height:40px;border-radius:14px;font-size:15px;font-weight:bold}#bl1{left:16px;top:14px}#bl2{left:100px;top:14px}#br1{right:16px;top:14px}#br2{right:100px;top:14px}#stick{position:absolute;right:190px;bottom:36px;width:110px;height:110px;border:2px solid rgba(255,255,255,.6);border-radius:50%;pointer-events:auto;touch-action:none;background:rgba(0,0,0,.2)}#nub{position:absolute;left:30px;top:30px;width:50px;height:50px;border-radius:50%;background:rgba(255,255,255,.35);border:2px solid rgba(255,255,255,.8)}</style><div id="pad"><div class="btn" id="bmenu">&#8942;</div><div class="btn sh" data-b="10" id="bl1">L1</div><div class="btn sh" data-b="12" id="bl2">L2</div><div class="btn sh" data-b="11" id="br1">R1</div><div class="btn sh" data-b="13" id="br2">R2</div><div class="btn dp" data-b="4" id="du">&#9650;</div><div class="btn dp" data-b="5" id="dd">&#9660;</div><div class="btn dp" data-b="6" id="dl">&#9664;</div><div class="btn dp" data-b="7" id="dr">&#9654;</div><div class="btn ab" data-b="9" id="bt">&#9651;</div><div class="btn ab" data-b="0" id="bb">&#10005;</div><div class="btn ab" data-b="1" id="bl">&#9633;</div><div class="btn ab" data-b="8" id="br">&#9711;</div><div class="btn sm" data-b="2" id="bselect">SELECT</div><div class="btn sm" data-b="3" id="bstart">START</div><div id="stick"><div id="nub"></div></div></div><script>function press(b,v){try{window.EJS_emulator.gameManager.simulateInput(0,b,v);}catch(e){}}document.querySelectorAll(".btn[data-b]").forEach(function(el){var b=+el.dataset.b;el.addEventListener("touchstart",function(e){e.preventDefault();el.classList.add("on");press(b,1);},{passive:false});el.addEventListener("touchend",function(e){e.preventDefault();el.classList.remove("on");press(b,0);},{passive:false});el.addEventListener("touchcancel",function(){el.classList.remove("on");press(b,0);});});document.getElementById("bmenu").addEventListener("touchstart",function(e){e.preventDefault();var m=document.querySelector(".ejs_menu_button");if(m){m.click();}},{passive:false});var stick=document.getElementById("stick"),nub=document.getElementById("nub"),dirs={4:0,5:0,6:0,7:0};function setDir(b,v){if(dirs[b]!=v){dirs[b]=v;press(b,v);}}stick.addEventListener("touchmove",function(e){e.preventDefault();var t=e.touches[0],r=stick.getBoundingClientRect();var x=t.clientX-r.left-55,y=t.clientY-r.top-55;var m=Math.min(34,Math.hypot(x,y)),a=Math.atan2(y,x);nub.style.left=(30+Math.cos(a)*m)+"px";nub.style.top=(30+Math.sin(a)*m)+"px";setDir(6,x<-16?1:0);setDir(7,x>16?1:0);setDir(4,y<-16?1:0);setDir(5,y>16?1:0);},{passive:false});function stickEnd(){nub.style.left="30px";nub.style.top="30px";[4,5,6,7].forEach(function(b){setDir(b,0);});}stick.addEventListener("touchend",stickEnd);stick.addEventListener("touchcancel",stickEnd);</script><script>window.onerror=function(m){document.getElementById("msg").innerText="Error: "+m};EJS_player="#game";EJS_core="psx";EJS_threads=false;EJS_gameUrl="http://127.0.0.1:$port/game.$ext";EJS_gameName="'+widget.g.name.replaceAll('"','')+'";EJS_pathtodata="https://cdn.emulatorjs.org/stable/data/";EJS_startOnLoaded=true;EJS_color="#8B2FF7";EJS_onGameStart=function(){document.getElementById("msg").style.display="none"};</script><script src="https://cdn.emulatorjs.org/stable/data/loader.js" onerror="document.getElementById(\'msg\').innerText=\'Engine download failed. Check internet.\'"></script></body></html>');
await req.response.close();}
});
ctrl=WebViewController()..setJavaScriptMode(JavaScriptMode.unrestricted)..setBackgroundColor(Colors.black)
..loadRequest(Uri.parse('http://127.0.0.1:$port/'));
final p=ctrl!.platform;
if(p is AndroidWebViewController){p.setAllowFileAccess(true);p.setAllowContentAccess(true);p.setMediaPlaybackRequiresUserGesture(false);p.setMixedContentMode(MixedContentMode.alwaysAllow);}
if(mounted)setState((){});
}
@override void dispose(){server?.close(force:true);
SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);super.dispose();}
@override Widget build(BuildContext c)=>Scaffold(backgroundColor:Colors.black,
body:ctrl==null?const Center(child:Text('Starting engine...',style:TextStyle(color:Colors.white))):WebViewWidget(controller:ctrl!));}
