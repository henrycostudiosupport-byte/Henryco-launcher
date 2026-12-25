import 'dart:async';
import 'package:flutter/material.dart';
void main()=>runApp(const HenrycoApp());
class HenrycoApp extends StatelessWidget{const HenrycoApp({super.key});
@override Widget build(BuildContext c)=>MaterialApp(debugShowCheckedModeBanner:false,title:'Henryco',theme:ThemeData.dark(useMaterial3:true).copyWith(scaffoldBackgroundColor:const Color(0xFF070B1E)),home:const Home());}
class Game{final String name,genre,size,platform;const Game(this.name,this.genre,this.size,this.platform);}
const ps1Names=['Tekken 3','Tekken 2','Crash Bandicoot','Crash Bandicoot 2','Crash Team Racing','Gran Turismo','Gran Turismo 2','Resident Evil','Resident Evil 2','Resident Evil 3','Final Fantasy VII','Final Fantasy VIII','Final Fantasy IX','Metal Gear Solid','Spyro the Dragon','Spyro 2','Tomb Raider','Tomb Raider II','Silent Hill','Dino Crisis','Driver','Driver 2','Need for Speed III','Ridge Racer Type 4','Street Fighter Alpha 3','Mortal Kombat Trilogy','WWF SmackDown','SmackDown 2','Tony Hawk Pro Skater 2','Syphon Filter','Medal of Honor','Castlevania SOTN','Chrono Cross','Xenogears','Parasite Eve','Twisted Metal 2','Ace Combat 3','Soul Blade'];
const ps2Names=['GTA III','GTA Vice City','GTA San Andreas','GTA Liberty City Stories','God of War','God of War II','Tekken 4','Tekken 5','NFS Underground','NFS Underground 2','NFS Most Wanted','NFS Carbon','DBZ Budokai 3','DBZ Tenkaichi 3','Resident Evil 4','Resident Evil Code Veronica','Shadow of the Colossus','ICO','Devil May Cry','Devil May Cry 3','Metal Gear Solid 2','Metal Gear Solid 3','Final Fantasy X','Final Fantasy XII','Kingdom Hearts','Kingdom Hearts II','Gran Turismo 3','Gran Turismo 4','WWE SmackDown vs Raw','WWE Here Comes The Pain','Mortal Kombat Deception','Prince of Persia Sands','Prince of Persia Warrior','Silent Hill 2','Silent Hill 3','Bully','Black','Burnout 3','FIFA 07','PES 6','Cricket 07'];
String genreOf(String n){n=n.toLowerCase();
if(n.contains('tekken')||n.contains('street')||n.contains('mortal')||n.contains('smack')||n.contains('wwe')||n.contains('wwf')||n.contains('soul')||n.contains('dbz'))return'Fighting';
if(n.contains('gran')||n.contains('need')||n.contains('nfs')||n.contains('ridge')||n.contains('crash team')||n.contains('burnout')||n.contains('driver'))return'Racing';
if(n.contains('resident')||n.contains('silent')||n.contains('dino')||n.contains('parasite'))return'Horror';
if(n.contains('final')||n.contains('chrono')||n.contains('xeno')||n.contains('kingdom'))return'RPG';
if(n.contains('fifa')||n.contains('pes')||n.contains('cricket')||n.contains('tony'))return'Sports';
return'Action';}
List<Game> games(bool isPs2)=>(isPs2?ps2Names:ps1Names).asMap().entries.map((e)=>Game(e.value,genreOf(e.value),isPs2?'${(1.2+e.key%40/10).toStringAsFixed(1)} GB':'${250+e.key*13%450} MB',isPs2?'PS2':'PS1')).toList();
final downloaded=<String>{};
class Cover extends StatelessWidget{final Game g;final double h;const Cover(this.g,{super.key,this.h=190});
@override Widget build(BuildContext c){final hue=(g.name.hashCode.abs()%360).toDouble();
final col=HSLColor.fromAHSL(1,hue,.85,.32).toColor();final col2=HSLColor.fromAHSL(1,(hue+60)%360,.9,.14).toColor();
IconData ic=g.genre=='Racing'?Icons.directions_car:g.genre=='Fighting'?Icons.sports_martial_arts:g.genre=='Horror'?Icons.nightlight_round:g.genre=='RPG'?Icons.auto_fix_high:g.genre=='Sports'?Icons.sports_soccer:Icons.videogame_asset;
return Container(height:h,decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[col,col2,Colors.black])),
child:Stack(children:[Positioned(top:0,left:0,right:0,child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),color:Colors.black54,child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text(g.platform=='PS2'?'PlayStation 2':'PlayStation',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:12)),const Text('△ ○ ✕ □',style:TextStyle(fontSize:12))]))),
Center(child:Icon(ic,size:h*.42,color:Colors.white24)),
Positioned(left:10,right:10,bottom:12,child:Column(children:[Text(g.name.toUpperCase(),textAlign:TextAlign.center,maxLines:2,style:TextStyle(fontSize:h*.11,fontWeight:FontWeight.w900,height:1.05,shadows:const[Shadow(blurRadius:8)])),const Text('HENRYCO CLASSICS',style:TextStyle(fontSize:8,letterSpacing:2,color:Colors.white70))]))]));}}
class Home extends StatefulWidget{const Home({super.key});@override State<Home> createState()=>_Home();}
class _Home extends State<Home>{bool ps2=false;String q='',genre='All';
@override Widget build(BuildContext c){var list=games(ps2).where((g)=>g.name.toLowerCase().contains(q.toLowerCase())&&(genre=='All'||g.genre==genre)).toList();
return Scaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
Row(children:[Container(width:56,height:56,decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),gradient:const LinearGradient(colors:[Color(0xFF7B2FF7),Color(0xFF12002E)]),border:Border.all(color:Colors.purpleAccent,width:2)),child:const Center(child:Text('HC',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900,fontStyle:FontStyle.italic)))),
const SizedBox(width:12),const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('HENRYCO',style:TextStyle(fontSize:28,fontWeight:FontWeight.w900,letterSpacing:2)),Text('GAME LAUNCHER',style:TextStyle(letterSpacing:4,color:Colors.white60,fontSize:11))]),
const Spacer(),Chip(label:Text('✓ ${downloaded.length} downloaded',style:const TextStyle(color:Colors.greenAccent)))]),
const SizedBox(height:18),
Container(decoration:BoxDecoration(color:const Color(0xFF0D1230),borderRadius:BorderRadius.circular(20)),padding:const EdgeInsets.all(6),child:Row(children:[tab(false),tab(true)])),
const SizedBox(height:14),
TextField(onChanged:(v)=>setState(()=>q=v),decoration:InputDecoration(hintText:'Search ${ps2?'PS2':'PS1'} games...',prefixIcon:const Icon(Icons.search),filled:true,fillColor:const Color(0xFF0D1230),border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none))),
const SizedBox(height:12),
SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:['All','Action','Racing','Fighting','Horror','RPG','Sports'].map((g)=>Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:Text(g),selected:genre==g,onSelected:(_)=>setState(()=>genre=g)))).toList())),
const SizedBox(height:16),
Text('${ps2?'PS2':'PS1'} Games  •  ${list.length}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900)),
const SizedBox(height:12),
GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:list.length,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:14,mainAxisSpacing:18,childAspectRatio:.62),
itemBuilder:(c,i){final g=list[i];final done=downloaded.contains(g.platform+g.name);
return InkWell(onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>Detail(g))).then((_)=>setState((){})),
child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Stack(children:[Cover(g),Positioned(left:8,bottom:8,child:CircleAvatar(backgroundColor:done?Colors.green:Colors.deepPurple,child:Icon(done?Icons.play_arrow:Icons.download,color:Colors.white)))]),
const SizedBox(height:8),Text(g.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),
Text('${g.size}  •  ${g.genre}',style:const TextStyle(color:Colors.white60,fontSize:12)),
if(done)const Text('✓ Downloaded',style:TextStyle(color:Colors.greenAccent,fontSize:12))]));})
])));}
Widget tab(bool v)=>Expanded(child:GestureDetector(onTap:()=>setState(()=>ps2=v),child:AnimatedContainer(duration:const Duration(milliseconds:250),padding:const EdgeInsets.symmetric(vertical:16),decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),gradient:ps2==v?const LinearGradient(colors:[Color(0xFF7B2FF7),Color(0xFF00B4FF)]):null),child:Column(children:[Text(v?'◎ PS2':'◎ PS1',style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900)),Text(v?'NEXT GEN GAMES':'CLASSIC GAMES',style:const TextStyle(fontSize:10,letterSpacing:2))]))));}
class Detail extends StatefulWidget{final Game g;const Detail(this.g,{super.key});@override State<Detail> createState()=>_Detail();}
class _Detail extends State<Detail>{double p=0;Timer? t;bool get done=>downloaded.contains(widget.g.platform+widget.g.name);
void start(){t=Timer.periodic(const Duration(milliseconds:80),(_){setState(()=>p+=.02);if(p>=1){p=1;t?.cancel();downloaded.add(widget.g.platform+widget.g.name);setState((){});}});}
@override void dispose(){t?.cancel();super.dispose();}
@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(backgroundColor:Colors.transparent,title:Text(widget.g.name)),
body:ListView(padding:const EdgeInsets.all(20),children:[Cover(widget.g,h:380),const SizedBox(height:20),
Text(widget.g.name,style:const TextStyle(fontSize:32,fontWeight:FontWeight.w900)),
Text('${widget.g.platform}  •  ${widget.g.genre}  •  ${widget.g.size}',style:const TextStyle(color:Colors.white60,fontSize:16)),
const SizedBox(height:24),
if(p>0&&!done)...[LinearProgressIndicator(value:p,minHeight:12,borderRadius:BorderRadius.circular(8)),const SizedBox(height:8),Text('Downloading... ${(p*100).toInt()}%')],
const SizedBox(height:16),
SizedBox(height:60,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:done?Colors.green:Colors.deepPurple,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18))),
onPressed:done?()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>Play(widget.g))):(p>0?null:start),
child:Text(done?'▶  PLAY':p>0?'DOWNLOADING...':'⬇  DOWNLOAD',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:Colors.white))))]));}
class Play extends StatelessWidget{final Game g;const Play(this.g,{super.key});
@override Widget build(BuildContext c)=>Scaffold(backgroundColor:Colors.black,body:SafeArea(child:Column(children:[
Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Padding(padding:EdgeInsets.all(12),child:Text('L1')),Text(g.name,style:const TextStyle(fontWeight:FontWeight.bold)),const Padding(padding:EdgeInsets.all(12),child:Text('R1'))]),
const Spacer(),const Icon(Icons.videogame_asset,size:90,color:Colors.purpleAccent),Text(g.name,style:const TextStyle(fontSize:26,fontWeight:FontWeight.w900)),
const Text('Game Starting...',style:TextStyle(color:Colors.white60)),const Spacer(),
Padding(padding:const EdgeInsets.all(20),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Icon(Icons.control_camera,size:90,color:Colors.white38),
Column(children:[const Text('△',style:TextStyle(fontSize:28,color:Colors.greenAccent)),Row(mainAxisSize:MainAxisSize.min,children:const[Text('□  ',style:TextStyle(fontSize:28,color:Colors.pinkAccent)),Text('○',style:TextStyle(fontSize:28,color:Colors.redAccent))]),const Text('✕',style:TextStyle(fontSize:28,color:Colors.blueAccent))])])),
TextButton(onPressed:()=>Navigator.pop(c),child:const Text('EXIT GAME'))])));}
