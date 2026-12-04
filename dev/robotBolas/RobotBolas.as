package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.media.Video;
	import flash.net.NetConnection;
	import flash.net.NetStream;
	import flash.events.ProgressEvent;
	import flash.events.NetStatusEvent;
	import flash.events.KeyboardEvent;
	import flash.ui.Keyboard;
	import flash.desktop.NativeApplication;
	import flash.system.Capabilities;
	import flash.ui.Mouse;
	import flash.display.StageDisplayState;
	import flash.display.StageScaleMode;
	import flash.display.NativeWindow;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.text.TextField;
	import flash.utils.setTimeout;
	import flash.net.ServerSocket;
	import flash.events.ServerSocketConnectEvent;
	import flash.net.Socket;
	import flash.media.Camera;
	import flash.geom.Rectangle;
	import flash.net.SharedObject;
	import flash.display.BitmapData;
	import flash.events.MouseEvent;
	
	
	public class RobotBolas extends MovieClip {

		var nc:NetConnection;
		var videoRobot:Video;
		var nsRobot:NetStream;
		var videoDidactico:Video;
		var nsDidactico:NetStream;
		
		var calibrar:MovieClip;
		
		var zumos:MovieClip;
		var marcadorTiempo:TextField;
		var marcadorFallos:MovieClip;
		var marcadorAciertos:MovieClip;
		const tiempoBase:Number=3*60;
		var tiempo:Number=tiempoBase;
		var timer:Timer=new Timer(1000);
		var lastZumo:Number=-1;
		
		var config:Object=null;
		// 0 = Proteinas   = Naranja  ( , , )
		// 1 = Vitamina A  = Rosa     ( , , )
		// 2 = Vitamina C  = Verde    ( , , )
		// 3 = Vitamina E  = Azul     ( , , )
		// 4 = Sin Azucar  = Negra    ( , , )
		// 5 = Fibra       = Amarilla ( , , )
		// 6 = Calcio      = Blanco   ( , , )
		// 7 = Potasio     = Rojo     ( , , )
		
		var bolasDetectadas=[];		
		var bolasZumos=[[0,1,2,3,5,7],	// ABC Naranja
						[0,1,2,3,5,7],	// NFC Naranja
						[0,1,2,3,5,7],	// Nectar Naranja
						[0,1,2,3,5,6],	// F+L Mediterraneo
						[1,2,3,4,5,6],	// F+L Melon Sandia
						[1,2,3,5,6,7],	// F+L Tropical
						[1,2,3,4,5,6],	// F+L Naranja Mango
						[0,2,3,4,5,7],	// Agua de Coco
						[0,1,2,4,5,7],	// Bahamas
						[0,1,2,4,6,7]	// F+Soja Fresa y Platano
						];
		var bolasZumoActual=[];
		var numBolasAcertadas=0;
		var numZumosAcertados=0;
		var minimoAcertar=5;
		
		var estado:Number=-1;
		const ESTADO_ESPERA:Number				=  0;
		const ESTADO_VIDEO1_ROBOT:Number		=  1;
		const ESTADO_VIDEO1_DIDACTICO:Number	=  2;
		const ESTADO_ESPERA_BOLAS:Number		=  3;
		const ESTADO_BOLAS_EXPLICACION:Number	=  4;
		const ESTADO_BOLAS_INICIO:Number		=  5;
		const ESTADO_BOLAS_NUEVO:Number			=  6;
		const ESTADO_BOLAS_ESCANEANDO:Number	=  7;
		const ESTADO_BOLAS_FALLO:Number			=  8;
		const ESTADO_BOLAS_FALLO_MARCADOR:Number=  9;
		const ESTADO_BOLAS_ACIERTO:Number		= 10;
		const ESTADO_BOLAS_FIN_TIEMPO:Number	= 11;
		const ESTADO_BOLAS_FIN_MARCADOR:Number	= 12;
		//const ESTADO_BOLAS_GRACIAS:Number		= 13;
		const ESTADO_ESPERA_VIDEO2:Number		= 13;
		const ESTADO_VIDEO2_ROBOT:Number		= 14;
		const ESTADO_VIDEO2_DIDACTICO:Number	= 15;
		const ESTADO_VIDEO2B_ROBOT:Number		= 16;
		const ESTADO_ESPERA_RA:Number			= 17;
		const ESTADO_VIDEO3_ROBOT:Number		= 18;
		const ESTADO_VIDEO3_DIDACTICO:Number	= 19;
		const ESTADO_VIDEO3B_ROBOT:Number		= 20;
		const ESTADO_ESPERA_IPADS:Number		= 21;
		const ESTADO_VIDEO4_ROBOT:Number		= 22;
		const ESTADO_VIDEO4_DIDACTICO:Number	= 23;
		const ESTADO_VIDEO4B_ROBOT:Number		= 24;
		const ESTADO_ESPERA_RECICLAJE:Number	= 25;
		const ESTADO_VIDEO_FINAL:Number			= 26;
		
		public function RobotBolas() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE, init);
		}
		
		public function init(e:Event) {
			// prepara posicion ventana
			stage.displayState=StageDisplayState.NORMAL;
			stage.scaleMode=StageScaleMode.NO_SCALE;
			var win:NativeWindow=stage.nativeWindow;
			win.x=0;
			win.y=0;
			win.width=1280+800;
			win.height=1280;
			if (!Capabilities.isDebugger) {
				Mouse.hide();
			}
			
			// configuracion
			loadConfig();
			
			// preparar streams de video (robot & didactico)
			nc=new NetConnection();
			nc.connect(null);
			nsRobot=new NetStream(nc);
			nsRobot.client=this;
			nsRobot.addEventListener(NetStatusEvent.NET_STATUS, statusChanged);
			videoRobot=new Video(800,1280);
			videoRobot.attachNetStream(nsRobot);
			areaR.contenido.addChild(videoRobot);
			
			nsDidactico=new NetStream(nc);
			nsDidactico.client=this;
			nsDidactico.addEventListener(NetStatusEvent.NET_STATUS, statusChanged);
			videoDidactico=new Video(1280,800);
			videoDidactico.attachNetStream(nsDidactico);
			areaD.contenido.addChild(videoDidactico);
			
			// capturar elementos del juego
			calibrar=areaD.calibrar;
			
			zumos=areaR.zumos;
			marcadorTiempo=areaR.marcadorTiempo;
			marcadorFallos=areaR.marcadorFallos;
			marcadorAciertos=areaR.marcadorAciertos;
			timer.addEventListener(TimerEvent.TIMER, timerTick);
			
			// preparar comunicacion con AR
			initARsocket();

			// iniciar camara para analisis
			initCam();
			
			// teclas
			stage.addEventListener(KeyboardEvent.KEY_DOWN, keyb);
			// escaneo por boton
			stage.addEventListener(MouseEvent.CLICK, lanzarEscaneo);
			stage.addEventListener(MouseEvent.RIGHT_CLICK, lanzarEscaneo);
			
			// ir a estado espera
			gotoEstado(ESTADO_ESPERA);
		}
		
		public function onMetaData(e:Object) {};
		public function onPlayStatus(e:Object) {};
		public function onXMPData(e:Object) {};
		public function onImageData(e:Object) {trace("onImageData");};
		public function statusChanged(e:NetStatusEvent) {
			//trace("status Changed: "+e.info.code);
			if (e.info.code == 'NetStream.Play.Stop') {
				gotoEstado(estado+1);	// por defecto, avanzar estado
			}
		}
		
		public function keyb(e:KeyboardEvent) {
			/*
			// se utiliza ESC/F5 para reiniciar por completo
			if (e.keyCode==Keyboard.ESCAPE) {
				NativeApplication.nativeApplication.exit();
				return;
			}
			//*/
			if (e.keyCode==Keyboard.C) {
				if (configurando) saveConfig();
				configurando=!configurando;
				calibrar.visible=configurando;
			}
			if (!configurando) {
				// ESC/F5=reiniciar PAGE_UP=retrocederr PAGE_DOWN=avanzar PERIOD=repetir  (otras END HOME SPACE PERIOD)
				if (e.keyCode==Keyboard.SPACE) lanzarEscaneo();
				else if (e.keyCode==Keyboard.PAGE_DOWN) avanzarEstado();	// siguiente
				else if (e.keyCode==Keyboard.PAGE_UP) retrocederEstado();	// anterior
				else if (e.keyCode==Keyboard.ESCAPE || e.keyCode==Keyboard.F5) reiniciarEstado();	// reiniciar todo
				else if (e.keyCode==Keyboard.PERIOD) repetirEstado();	// repetir actual
				else gotoEstadoNum(String.fromCharCode(e.charCode));
				
			} else {// configurando
				keybConfig(e);
			}
		}
		
		public function lanzarEscaneo(e:Object=null) {
			if (!configurando && estado==ESTADO_BOLAS_NUEVO) {
				// escanear bolas
				escanear();
				// lanzar video de escaneo
				gotoEstado(this.ESTADO_BOLAS_ESCANEANDO);
			}
		}
		
		public function estadoNum():Number {
			if (estado==this.ESTADO_ESPERA) return 0;
			if (estado>=this.ESTADO_VIDEO1_ROBOT && estado<this.ESTADO_BOLAS_EXPLICACION) return 1;
			if (estado>=this.ESTADO_BOLAS_EXPLICACION && estado<this.ESTADO_BOLAS_INICIO) return 2;
			if (estado>=this.ESTADO_BOLAS_INICIO && estado<this.ESTADO_VIDEO2_ROBOT) return 3;
			if (estado>=this.ESTADO_VIDEO2_ROBOT && estado<this.ESTADO_ESPERA_RA) return 4;
			if (estado>=this.ESTADO_ESPERA_RA && estado<this.ESTADO_VIDEO3_ROBOT) return 5;
			if (estado>=this.ESTADO_VIDEO3_ROBOT && estado<this.ESTADO_VIDEO4_ROBOT) return 6;
			if (estado>=this.ESTADO_VIDEO4_ROBOT && estado<this.ESTADO_VIDEO_FINAL) return 7;
			if (estado==this.ESTADO_VIDEO_FINAL) return 8;
			return -1;
		}
		public var pasosRA:Number=0;
		public function avanzarEstado() {
			trace("avanzar");
			var target:Number=estadoNum()+1;
			if (target==6) {
				pasosRA++;
				if (pasosRA<=1) {
					notificarARsiguiente();
					return; // no avanzar al siguiente bloque
				}
			}
			if (target<=8) gotoEstadoNum(target.toString());
			else reiniciarEstado();	// volver a empezar
		}
		public function retrocederEstado() {
			trace("retroceder");
			var target:Number=estadoNum()-1;
			if (target>=0) gotoEstadoNum(target.toString());
			else reiniciarEstado();	// seguir en espera
		}
		public function reiniciarEstado() {
			trace("reiniciar");
			gotoEstadoNum("0");	// directo a espera
		}
		public function repetirEstado() {
			trace("repetir");
			var target:Number=estadoNum();
			if (target>=0 && target<=7) gotoEstadoNum(target.toString());
			else reiniciarEstado();	// no deberia... pero si no estás en nigun estado reconocido, ir a en espera
		}
		public function gotoEstadoNum(target:String) {
			trace("  ("+target+")");
			switch (target) {
					case "0":
						// ir a espera
						finTodo();
						gotoEstado(this.ESTADO_ESPERA);
						break;
					case "1":
						// iniciar bienvenida
						finTodo();
						gotoEstado(this.ESTADO_VIDEO1_ROBOT);
						break;
					case "2":
						// iniciar juego (con explicacion)
						finTodo();
						gotoEstado(this.ESTADO_BOLAS_EXPLICACION);
						break;
					case "3":
						// volver a jugar (sin explicacion)
						finTodo();
						gotoEstado(this.ESTADO_BOLAS_INICIO);
						break;
					case "4":
						// segundo bloque de videos
						finTodo();
						gotoEstado(this.ESTADO_VIDEO2_ROBOT);
						break;
					case "5":
						// iniciar juego RA
						finTodo();
						gotoEstado(this.ESTADO_ESPERA_RA);
						break;
					case "6":
						// tercer bloque de videos
						finTodo();
						gotoEstado(this.ESTADO_VIDEO3_ROBOT);
						break;
					case "7":
						// cuaerto bloque de videos
						finTodo();
						gotoEstado(this.ESTADO_VIDEO4_ROBOT);
						break;
					case "8":
						// bloque de videos de despedida
						finTodo();
						gotoEstado(this.ESTADO_VIDEO_FINAL);
						break;
					default:
						break;
				}
		}
		
		public function timerTick(e:Event) {
			if (estado>ESTADO_BOLAS_INICIO && estado<ESTADO_BOLAS_FIN_TIEMPO) {
				if (estado==ESTADO_BOLAS_NUEVO) tiempo--;		// contar SOLO mientras estoy esperando a que pongan bolas (no comprobando, ni videos de acierto/fallo)
				if (tiempo>=0) {
					marcadorTiempo.text=toMinSec(tiempo);
					timer.start();
				} else {
					if (estado==this.ESTADO_BOLAS_NUEVO) gotoEstado(ESTADO_BOLAS_FIN_TIEMPO);
				}
			} else {
				tiempo=0;
				timer.stop();
			}
		}
		public function toMinSec(t:Number):String {
			var mins:Number=0;
			while (t>=60) {mins++;t-=60;}
			var out:String="";
			if (mins>0) out=(mins.toString())+":";
			if (t<10) out+="0";
			out+=t.toString();
			return out;
		}

		public function gotoEstado(nuevoEstado, doExit:Boolean=true) {
			//if (nuevoEstado==estado) return;	// no repetir inicio de un estado en que ya estoy
			if (doExit) {
				// salir del estado actual
				switch(estado) {
					case ESTADO_ESPERA:
						break;
					case ESTADO_VIDEO1_ROBOT:
						finVideoRobot();
						break;
					case ESTADO_VIDEO1_DIDACTICO:
						finVideoDidactico();
						break;
					case ESTADO_ESPERA_BOLAS:
						break;
					case ESTADO_BOLAS_EXPLICACION:
						finVideoRobot();
						break;
					case ESTADO_BOLAS_INICIO:
						break;
					case ESTADO_BOLAS_NUEVO:
						break;
					case ESTADO_BOLAS_ESCANEANDO:
						finVideoRobot();
						if (numBolasAcertadas>=minimoAcertar) {
							gotoEstado(this.ESTADO_BOLAS_ACIERTO,false);
						} else {
							gotoEstado(this.ESTADO_BOLAS_FALLO,false);
						}
						return;
						break;
					case ESTADO_BOLAS_FALLO:
						finVideoRobot();
						break;
					case ESTADO_BOLAS_FALLO_MARCADOR:
						// tras mostrar marcador, elegir nuevo zumo
						marcadorFallos.visible=false;
						if (tiempo>0) gotoEstado(ESTADO_BOLAS_NUEVO, false);
						else gotoEstado(ESTADO_BOLAS_FIN_TIEMPO, false);
						return;
						break;
					case ESTADO_BOLAS_ACIERTO:
						// tras mostrar acierto, elegir nuevo zumo
						finVideoRobot();
						if (tiempo>0) gotoEstado(ESTADO_BOLAS_NUEVO, false);
						else gotoEstado(ESTADO_BOLAS_FIN_TIEMPO, false);
						return;
						break;
					case ESTADO_BOLAS_FIN_TIEMPO:
						finVideoRobot();
						break;
					case ESTADO_BOLAS_FIN_MARCADOR:
						// tras mostrar marcador, ir a "gracias por participar"
						marcadorAciertos.visible=false;
						break;
					/*
					case ESTADO_BOLAS_GRACIAS:
						finVideoRobot();
						break;
					//*/
					case ESTADO_ESPERA_VIDEO2:
						break;
					case ESTADO_VIDEO2_ROBOT:
						finVideoRobot();
						break;
					case ESTADO_VIDEO2_DIDACTICO:
						finVideoDidactico();
						break;
					case ESTADO_VIDEO2B_ROBOT:
						finVideoRobot();
						finAR();
						break;
					case ESTADO_ESPERA_RA:
						// avisar RA, fin de juego (para irnos, o reiniciar)
						finAR();
						break;
					case ESTADO_VIDEO3_ROBOT:
						finVideoRobot();
						break;
					case ESTADO_VIDEO3_DIDACTICO:
						finVideoDidactico();
						break;
					case ESTADO_VIDEO3B_ROBOT:
						finVideoRobot();
						break;
					case ESTADO_ESPERA_IPADS:
						break;
					case ESTADO_VIDEO4_ROBOT:
						finVideoRobot();
						break;
					case ESTADO_VIDEO4_DIDACTICO:
						finVideoDidactico();
						break;
					case ESTADO_VIDEO4B_ROBOT:
						finVideoRobot();
						break;
					case ESTADO_VIDEO_FINAL:
						finVideoRobot();
						break;
					default:
						break;
				}
			}
			// cambiar de estado
			estado=nuevoEstado;
			// entrar al nuevo estado
			switch(estado) {
				case ESTADO_ESPERA:
					finTodo();
					break;
				case ESTADO_VIDEO1_ROBOT:
					videoRobot.visible=true;
					nsRobot.play("data/video1_robot.mov");
					break;
				case ESTADO_VIDEO1_DIDACTICO:
					videoDidactico.visible=true;
					nsDidactico.play("data/video1_didactico.mp4");
					break;
				case ESTADO_ESPERA_BOLAS:
					break;
				case ESTADO_BOLAS_EXPLICACION:
					videoRobot.visible=true;
					areaD.explicacion.visible=true;
					nsRobot.play("data/bolas_explicacion.mov");
					break;
				case ESTADO_BOLAS_INICIO:
						// iniciar nuevo juego (tiempo 1')
						areaD.explicacion.visible=true;
						tiempo=tiempoBase;
						lastZumo=-1;
						marcadorTiempo.text=toMinSec(tiempo);
						marcadorTiempo.visible=true;
						timer.reset();
						timer.start();
						numZumosAcertados=0;
						// cambiar automaticamente a ESTADO_BOLAS_NUEVO
						gotoEstado(ESTADO_BOLAS_NUEVO);
					break;	
				case ESTADO_BOLAS_NUEVO:
						// elegir (y mostrar) un nuevo zumo
						zumos.visible=false;
						var zumo:Number;
						do {
							zumo=Math.floor(Math.random()*zumos.totalFrames);
						} while (zumo==lastZumo);
						lastZumo=zumo;
						zumos.gotoAndStop(zumo);
						zumos.visible=true;
						trace("Bolas NuevoZumo #"+zumo+" = "+bolasZumos[zumo]);
						bolasZumoActual=bolasZumos[zumo];
					break;
				case ESTADO_BOLAS_ESCANEANDO:
					// mostrar video como si estuviera escaneando
					videoRobot.visible=true;
					nsRobot.play("data/bolas_escaneando.mov");
					break;
				case ESTADO_BOLAS_FALLO:
					// elegir un video de fallo
					videoRobot.visible=true;
					//var cual=Math.floor(Math.random()*4)+1;
					//nsRobot.play("data/bolas_fallo"+cual+".mov");
					nsRobot.play("data/bolas_fallo.mov");
					break;
				case ESTADO_BOLAS_FALLO_MARCADOR:
					// mostrar marcador con fallos
					marcadorFallos.visible=true;
					marcadorFallos.fallos.text=numBolasAcertadas.toString();
					// esperar unos segundos...
					setTimeout(gotoEstado,5000,ESTADO_BOLAS_NUEVO);
					// ... y elegir nuevo zumo.
					break;
				case ESTADO_BOLAS_ACIERTO:
					// mostrar video de acierto
					videoRobot.visible=true;
					nsRobot.play("data/bolas_acierto.mov");
					break;
				case ESTADO_BOLAS_FIN_TIEMPO:
					// mostrar video FIN DE JUEGO
					videoRobot.visible=true;
					nsRobot.play("data/bolas_fin.mov");
					marcadorFallos.visible=false;
					zumos.visible=false;
					marcadorTiempo.visible=false;
					break;
				case ESTADO_BOLAS_FIN_MARCADOR:
					// mostrar marcador zumos
					marcadorAciertos.visible=true;
					marcadorAciertos.aciertos.text=numZumosAcertados.toString();
					// esperar unos segundos...
					//setTimeout(gotoEstado,5000,ESTADO_BOLAS_GRACIAS);
					setTimeout(gotoEstado,5000,ESTADO_ESPERA_VIDEO2);
					// ... y mostrar "gracias por participar"
					break;
				/*
				case ESTADO_BOLAS_GRACIAS:
					// mostrar video de acierto
					videoRobot.visible=true;
					nsRobot.play("data/bolas_gracias.mov");
					break;
				//*/
				case ESTADO_ESPERA_VIDEO2:
					break;
				case ESTADO_VIDEO2_ROBOT:
					videoRobot.visible=true;
					nsRobot.play("data/video2_robot.mov");
					break;
				case ESTADO_VIDEO2_DIDACTICO:
					videoDidactico.visible=true;
					nsDidactico.play("data/video2_didactico.mp4");
					break;
				case ESTADO_VIDEO2B_ROBOT:
					videoRobot.visible=true;
					nsRobot.play("data/video2b_robot.mov");
					notificarARprevio();
					break;
				case ESTADO_ESPERA_RA:
					// avisar RA, inicio de juego
					pasosRA=0;
					notificarARini();
					break;
				case ESTADO_VIDEO3_ROBOT:
					videoRobot.visible=true;
					nsRobot.play("data/video3_robot.mov");
					break;
				case ESTADO_VIDEO3_DIDACTICO:
					videoDidactico.visible=true;
					nsDidactico.play("data/video3_didactico.mp4");
					break;
				case ESTADO_VIDEO3B_ROBOT:
					videoRobot.visible=true;
					nsRobot.play("data/video3b_robot.mov");
					break;
				case ESTADO_ESPERA_IPADS:
					break;
				case ESTADO_VIDEO4_ROBOT:
					videoRobot.visible=true;
					nsRobot.play("data/video4_robot.mov");
					break;
				case ESTADO_VIDEO4_DIDACTICO:
					videoDidactico.visible=true;
					nsDidactico.play("data/video4_didactico.mp4");
					break;
				case ESTADO_VIDEO4B_ROBOT:
					videoRobot.visible=true;
					nsRobot.play("data/video4b_robot.mov");
					break;
				case ESTADO_VIDEO_FINAL:
					videoRobot.visible=true;
					nsRobot.play("data/video_final.mov");
					break;
				default:
					break;
			}
		}


		function finJuego() {
			zumos.visible=false;
			areaD.explicacion.visible=false;
			tiempo=0;
			marcadorTiempo.visible=false;
			marcadorFallos.visible=false;
			marcadorAciertos.visible=false;
			timer.stop();
		}
		function finAR() {
			// notificar a Juego RA (por socket)
			notificarARfin();
		}
		function finVideoRobot() {
			videoRobot.visible=false;
			nsRobot.pause();
		}
		function finVideoDidactico() {
			videoDidactico.visible=false;
			nsDidactico.pause();
		}
		function finTodo() {
			finJuego();
			//finAR();
			finVideoRobot();
			finVideoDidactico();
		}
		
		// ----------------------------------------- analisis de camara
		
		var camara:Camera;
		var camVideo:Video;
		var cursores:Array;		
		var colorTest:Array;
		var colorText:ColorText;
		var umbralText:ColorTest;
		function initCam() {
			calibrar.visible=false;
			
			camara=Camera.getCamera();
			camara.setMode(1280,800,30);
			camVideo=new Video(1280,800);
			camVideo.attachCamera(camara);
			camVideo.visible=true;
			calibrar.addChild(camVideo);
			
			// crear cursores de donde leer color
			cursores=new Array();
			colorTest=new Array();
			for (var i:int=0;i<6;i++) {
				var configC=config.cursores[i];
				var c:Cursor=new Cursor();
				c.width=configC.w;
				c.height=configC.h;
				c.x=configC.x;
				//c.width*2*i;
				c.y=configC.y;
				c.gotoAndStop(1);
				cursores.push(c);
				calibrar.addChild(c);

				var ct:ColorTest=new ColorTest();
				ct.colorName.text="";
				ct.x=c.x; ct.y=c.y;
				colorTest.push(ct);
				calibrar.addChild(ct);
			}
			colorText=new ColorText();
			calibrar.addChild(colorText);
			umbralText=new ColorTest();
			umbralText.colorName.text="Umbral: "+config.umbral;
			umbralText.y=umbralText.height;
			umbralText.x=areaD.width-umbralText.width;
			calibrar.addChild(umbralText);
		}
		
		var bmd:BitmapData=null;
		var coloresDetectados:Array;
		function escanear() {			
			if (bmd==null) bmd=new BitmapData(camara.width, camara.height);
			camara.drawToBitmapData(bmd);
			var ba:Vector.<uint>;
			var mr:Number=0, mg:Number=0, mb:Number=0, ml:Number=0;
			var area:Number;
			coloresDetectados=new Array();
			
			for (var cursorIndex=0;cursorIndex<cursores.length;cursorIndex++) {
				//*
				var curs:MovieClip=(cursores[cursorIndex] as MovieClip);
				curs.gotoAndStop(1);
				var rect:Rectangle=curs.getBounds(camVideo);
				var relx:Number=camara.width/camVideo.width;
				var rely:Number=camara.height/camVideo.height;
				rect.x*=relx; rect.y*=rely;
				rect.width*=relx; rect.height*=rely;
				//*/
				/*
				var curs:Object=config.cursores[cursorIndex];
				var rect:Rectangle=new Rectangle(curs.x,curs.y,curs.w,curs.h);
				var relx:Number=camara.width/camVideo.width;
				var rely:Number=camara.height/camVideo.height;
				rect.x*=relx; rect.y*=rely;
				rect.width*=relx; rect.height*=rely;
				//*/
				
				ba=bmd.getVector(rect);
				area=ba.length;
				mr=mg=mb=0;
				if (area>0) {
					mr=mg=mb=0;
					for (var i=0;i<area;i++) {
						var temp:uint=ba[i];
						mr+=((temp & 0x00FF0000)>>16);
						mg+=((temp & 0x0000FF00)>>8);
						mb+=(temp & 0x000000FF);
					}
					mr/=area;
					mg/=area;
					mb/=area;
					
					ml=(mr+mg+mb)/3.0;//255
					if (ml>0) {
						mr=255*mr/ml;
						mg=255*mg/ml;
						mb=255*mb/ml;
					}
					
				}
				
				coloresDetectados.push({r:mr, g:mg, b:mb});
				
				// buscar si se detecta coincidencia con los colores de calibracion
				//trace("Cursor: "+cursorIndex+"   ("+mr+", "+mg+", "+mb+")");
				var minDiff=255*3;
				bolasDetectadas[cursorIndex]=-1;
				colorTest[cursorIndex].colorName.text="<none>"+"()\n\tR:"+mr.toFixed(2)+"\n\tG:"+mg.toFixed(2)+"\n\tB:"+mb.toFixed(2);
				for (var j=0;j<config.colores[cursorIndex].length;j++) {
					var colorAComparar=config.colores[cursorIndex][j];
					// calcular diferencia
					var dr:Number=Math.abs(mr-colorAComparar.r);
					var dg:Number=Math.abs(mg-colorAComparar.g);
					var db:Number=Math.abs(mb-colorAComparar.b);
					var diff:Number=(dr+dg+db)/3.0;
					//trace("  comp: ("+colorAComparar.r+", "+colorAComparar.g+", "+colorAComparar.b+") : "+colorAComparar.nombre);
					//trace("  diff: ("+dr+", "+dg+", "+db+") : "+diff+" <? "+config.umbral+" = "+((diff<config.umbral)?"SI":"NO"));
					if (diff<config.umbral && diff<minDiff) {
						bolasDetectadas[cursorIndex]=j;
						minDiff=diff;
						colorTest[cursorIndex].colorName.text=colorAComparar.nombre+"("+diff.toFixed(2)+")\n\tR:"+mr.toFixed(2)+"\n\tG:"+mg.toFixed(2)+"\n\tB:"+mb.toFixed(2);
					}
				}
			}
			
			numBolasAcertadas=0;
			// buscar bolas acertadas
			var bolasActuales=bolasZumoActual.concat();
			for (var detectada=0;detectada<bolasDetectadas.length;detectada++) {
				for (var bolaBuscada=0;bolaBuscada<bolasActuales.length;bolaBuscada++) {
					if (bolasDetectadas[detectada]==bolasActuales[bolaBuscada]) {
						// bola detectadas era una de las buscadas
						numBolasAcertadas++;
						// eliminar de (bolasActuales) para que no cuente doble si pusieron dos bolas(Detectadas) iguales
						bolasActuales.splice(bolaBuscada,1);
					}
				}
			}
			
			// acierto
			if (numBolasAcertadas>=minimoAcertar) numZumosAcertados++;
		}

			
		
		
		// --------------------------------------- RA (comunicacion por socket)
		var server:ServerSocket;
		var client:Socket=null;
		function initARsocket() {
			server=new ServerSocket();
			server.bind(10000);
			server.addEventListener(ServerSocketConnectEvent.CONNECT, socketConnect);
			server.listen();
		}
		function socketConnect(e:ServerSocketConnectEvent) {
			client=e.socket;
			client.addEventListener(Event.CLOSE, socketDisconnect);
		}
		function socketDisconnect(e:Event) {
			client=null;
		}
		function notificarARprevio() {
			//trace("AR Previo");
			if (client!=null && client.connected) {
				client.writeUTFBytes("P");
				client.flush();
			}
		}
		function notificarARini() {
			//trace("AR Init");
			if (client!=null && client.connected) {
				client.writeUTFBytes("I");
				client.flush();
			}
		}
		function notificarARsiguiente() {
			//trace("AR NExt");
			if (client!=null && client.connected) {
				client.writeUTFBytes("N");
				client.flush();
			}
		}
		function notificarARfin() {
			//trace("AR End");
			if (client!=null && client.connected) {
				client.writeUTFBytes("E");
				client.flush();
			}
		}
		
		
		// ------------------------------------------ config
		var so:SharedObject=null;
		var configurando:Boolean=false;
		function loadConfig() {
			if (so==null) so=SharedObject.getLocal("config");
			if (so.data.config==undefined) {
				// save default values
				resetConfig();
				so.data.config=config;
				so.flush();
				trace("default config");
			}
			config=so.data.config;
			trace("load config");
		}
		function saveConfig() {
			if (so==null) so=SharedObject.getLocal("config");
			so.data.config=config;
			so.flush();
			trace("save config");
		}
		
		var calibCursor=null;var calibCursorIndex=-1;
		var calibColor=null;var calibColorIndex=-1; 
		var calibTest=null;
		function keybConfig(e:KeyboardEvent) {
			if (e.keyCode==Keyboard.R && e.ctrlKey) {
				// reset config
				resetConfig();
				saveConfig();
				return;
			}
			
			if (calibCursor!=null) calibCursor.gotoAndStop(1);
			if (e.keyCode==Keyboard.Q) {calibCursorIndex=0; calibCursor=cursores[0]; calibTest=colorTest[0];}
			if (e.keyCode==Keyboard.W) {calibCursorIndex=1; calibCursor=cursores[1]; calibTest=colorTest[1];}
			if (e.keyCode==Keyboard.E) {calibCursorIndex=2; calibCursor=cursores[2]; calibTest=colorTest[2];}
			if (e.keyCode==Keyboard.A) {calibCursorIndex=3; calibCursor=cursores[3]; calibTest=colorTest[3];}
			if (e.keyCode==Keyboard.S) {calibCursorIndex=4; calibCursor=cursores[4]; calibTest=colorTest[4];}
			if (e.keyCode==Keyboard.D) {calibCursorIndex=5; calibCursor=cursores[5]; calibTest=colorTest[5];}
			if (calibCursor!=null) calibCursor.gotoAndStop(2);
			if (calibCursor!=null) {
				var incr:Number=1;
				if (e.shiftKey) incr=10;
				if (e.ctrlKey) {
					// tamaño
					if (e.keyCode==Keyboard.RIGHT) 	{calibCursor.width+=incr; config.cursores[calibCursorIndex].w+=incr;}
					if (e.keyCode==Keyboard.LEFT) 	{calibCursor.width-=incr; config.cursores[calibCursorIndex].w-=incr;}
					if (e.keyCode==Keyboard.UP)		{calibCursor.height-=incr; config.cursores[calibCursorIndex].h-=incr;}
					if (e.keyCode==Keyboard.DOWN)	{calibCursor.height+=incr; config.cursores[calibCursorIndex].h+=incr;}
				} else {
					// posicion
					if (e.keyCode==Keyboard.RIGHT)	{calibCursor.x+=incr; config.cursores[calibCursorIndex].x+=incr;}
					if (e.keyCode==Keyboard.LEFT) 	{calibCursor.x-=incr; config.cursores[calibCursorIndex].x-=incr;}
					if (e.keyCode==Keyboard.UP) 	{calibCursor.y-=incr; config.cursores[calibCursorIndex].y-=incr;}
					if (e.keyCode==Keyboard.DOWN) 	{calibCursor.y+=incr; config.cursores[calibCursorIndex].y+=incr;}
					if (calibTest!=null) {
						calibTest.x=calibCursor.x;
						calibTest.y=calibCursor.y;
					}
				}
			}
			if (e.keyCode==Keyboard.NUMBER_1) {calibColorIndex=0; calibColor=config.colores[0][0];}
			if (e.keyCode==Keyboard.NUMBER_2) {calibColorIndex=1; calibColor=config.colores[0][1];}
			if (e.keyCode==Keyboard.NUMBER_3) {calibColorIndex=2; calibColor=config.colores[0][2];}
			if (e.keyCode==Keyboard.NUMBER_4) {calibColorIndex=3; calibColor=config.colores[0][3];}
			if (e.keyCode==Keyboard.NUMBER_5) {calibColorIndex=4; calibColor=config.colores[0][4];}
			if (e.keyCode==Keyboard.NUMBER_6) {calibColorIndex=5; calibColor=config.colores[0][5];}
			if (e.keyCode==Keyboard.NUMBER_7) {calibColorIndex=6; calibColor=config.colores[0][6];}
			if (e.keyCode==Keyboard.NUMBER_8) {calibColorIndex=7; calibColor=config.colores[0][7];}
			if (calibColor!=null) colorText.colorName.text=calibColor.nombre;
			
			if (e.keyCode==Keyboard.O && config.umbral>0) config.umbral--;
			if (e.keyCode==Keyboard.P && config.umbral<255) config.umbral++;
			umbralText.colorName.text="Umbral: "+config.umbral;
			
			if (e.keyCode==Keyboard.ENTER) {
				// capturar color actual				
				if (calibColor!=null) {
					this.escanear();	// tomamos colores para cada cursor
					for (var cursorIndex:uint=0;cursorIndex<cursores.length;cursorIndex++) {
						// tomar el rgb leido del cursor activo
						var readColor=coloresDetectados[cursorIndex];
						// y asignarlo al color activo
						config.colores[cursorIndex][calibColorIndex].r=readColor.r;
						config.colores[cursorIndex][calibColorIndex].g=readColor.g;
						config.colores[cursorIndex][calibColorIndex].b=readColor.b;
					}
					this.escanear();	// volver a escanear, para comprobar que se auto-reconoce el recien capturado
				}
				//*/
			}
			if (e.keyCode==Keyboard.SPACE) {
				this.escanear();
			}
		}
		
		public function resetConfig() {
			config={
				cursores: [
					{x:100, y:100, w:50, h:50},
					{x:200, y:100, w:50, h:50},
					{x:300, y:100, w:50, h:50},
					{x:100, y:200, w:50, h:50},
					{x:200, y:200, w:50, h:50},
					{x:300, y:200, w:50, h:50},
				],
				umbral: 32,
				colores: [
					[{r: 128, g:255, b:  0, nombre:"Naranja"},{r: 255, g:128, b:  0, nombre:"Rosa"},{r:   0, g:255, b:  0, nombre:"Verde"},{r:   0, g:  0, b:255, nombre:"Azul"},
					{r:   0, g:  0, b:  0, nombre:"Negra"},{r: 255, g:255, b:  0, nombre:"Amarilla"},{r: 255, g:255, b:255, nombre:"Blanca"},{r: 255, g:  0, b:  0, nombre:"Roja"}],
					[{r: 128, g:255, b:  0, nombre:"Naranja"},{r: 255, g:128, b:  0, nombre:"Rosa"},{r:   0, g:255, b:  0, nombre:"Verde"},{r:   0, g:  0, b:255, nombre:"Azul"},
					{r:   0, g:  0, b:  0, nombre:"Negra"},{r: 255, g:255, b:  0, nombre:"Amarilla"},{r: 255, g:255, b:255, nombre:"Blanca"},{r: 255, g:  0, b:  0, nombre:"Roja"}],
					[{r: 128, g:255, b:  0, nombre:"Naranja"},{r: 255, g:128, b:  0, nombre:"Rosa"},{r:   0, g:255, b:  0, nombre:"Verde"},{r:   0, g:  0, b:255, nombre:"Azul"},
					{r:   0, g:  0, b:  0, nombre:"Negra"},{r: 255, g:255, b:  0, nombre:"Amarilla"},{r: 255, g:255, b:255, nombre:"Blanca"},{r: 255, g:  0, b:  0, nombre:"Roja"}],
					[{r: 128, g:255, b:  0, nombre:"Naranja"},{r: 255, g:128, b:  0, nombre:"Rosa"},{r:   0, g:255, b:  0, nombre:"Verde"},{r:   0, g:  0, b:255, nombre:"Azul"},
					{r:   0, g:  0, b:  0, nombre:"Negra"},{r: 255, g:255, b:  0, nombre:"Amarilla"},{r: 255, g:255, b:255, nombre:"Blanca"},{r: 255, g:  0, b:  0, nombre:"Roja"}],
					[{r: 128, g:255, b:  0, nombre:"Naranja"},{r: 255, g:128, b:  0, nombre:"Rosa"},{r:   0, g:255, b:  0, nombre:"Verde"},{r:   0, g:  0, b:255, nombre:"Azul"},
					{r:   0, g:  0, b:  0, nombre:"Negra"},{r: 255, g:255, b:  0, nombre:"Amarilla"},{r: 255, g:255, b:255, nombre:"Blanca"},{r: 255, g:  0, b:  0, nombre:"Roja"}],
					[{r: 128, g:255, b:  0, nombre:"Naranja"},{r: 255, g:128, b:  0, nombre:"Rosa"},{r:   0, g:255, b:  0, nombre:"Verde"},{r:   0, g:  0, b:255, nombre:"Azul"},
					{r:   0, g:  0, b:  0, nombre:"Negra"},{r: 255, g:255, b:  0, nombre:"Amarilla"},{r: 255, g:255, b:255, nombre:"Blanca"},{r: 255, g:  0, b:  0, nombre:"Roja"}]
				]
			};
		}

	}
	
}
