package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	import flash.events.Event;
	import flash.display.StageScaleMode;
	import flash.display.StageDisplayState;
	import flash.utils.setTimeout;
	import flash.utils.clearTimeout;
	import flash.ui.Mouse;
	import flash.media.Video;
	import flash.net.NetStream;
	import flash.net.NetConnection;
	import flash.events.NetStatusEvent;
	import flash.media.StageVideo;
	import flash.geom.Rectangle;
	import flash.media.Sound;
	
	public class Zumos extends MovieClip {
		
		var ngrupo0:Number=-1;
		var ngrupo1:Number=-1;
		var ngrupo2:Number=-1;
		var jugando:Boolean=false;
		
		var video:StageVideo;
		var nc:NetConnection=null;
		var ns:NetStream=null;
		
		var resetTime:uint=0;
		
		public function Zumos() {
			// constructor code
			stop();
			Mouse.hide();
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		public function init(e:Event) {
			stage.scaleMode=StageScaleMode.EXACT_FIT;
			stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;

			nc=new NetConnection();
			nc.connect(null);
			ns=new NetStream(nc);
			ns.client=this;
			ns.bufferTime=10;
			ns.addEventListener(NetStatusEvent.NET_STATUS, statusChanged);
			video=stage.stageVideos[0];
			video.viewPort=new Rectangle(0,0,2048,1536);	//1024x768
			video.attachNetStream(ns);
			
			estado(1);
		}
		
		public function onMetaData(e:Object) {};
		public function onPlayStatus(e:Object) {};
		public function onXMPData(e:Object) {};
		public function statusChanged(e:NetStatusEvent) {
			//trace("status Changed: "+e.info.code);
			if (e.info.code == 'NetStream.Play.Stop') {
				if ((!ns.time>0)) return;
				bFin.visible=true;
				bFin.addEventListener(MouseEvent.CLICK, function(e){estado(1);});
				resetTime=setTimeout(reset,60000);
				//estado(1);	// por defecto, avanzar estado
			}
		}
		
		public function estado(n:Number) {
			gotoAndStop(n);
			switch(n) {
				case 1:
					clearTimeout(resetTime);
					bJugar.addEventListener(MouseEvent.CLICK, bJugarClick);
					jugando=false;
					break;
				case 2:
					bLicuar.visible=false;
					grupo0.visible=grupo1.visible=grupo2.visible=false;
					ngrupo0=ngrupo1=ngrupo2=-1;
					naranja.config(0,0,this);
					zanahoria.config(0,1,this);
					kiwi.config(0,2,this);
					papaya.config(1,0,this);
					manzana.config(1,1,this);
					melon.config(1,2,this);
					platano.config(2,0,this);
					leche.config(2,1,this);
					jugando=true;
					resetTime=setTimeout(reset,60000);
					break;
				case 3:
					clearTimeout(resetTime);
					bFin.visible=false;
					// lanzar video
					var filename:String="videos/"+(ngrupo0+1).toString()+(ngrupo1+1).toString()+(ngrupo2+1).toString()+"_b.mp4";
					ns.play(filename);
					break;
				default:
					break;
			}
		}
		
		public function setItem(grupo,item) {
			if (!jugando) return;
			
			if (grupo==0) {ngrupo0=item; grupo0.gotoAndStop(item+1); grupo0.visible=true;}
			else if (grupo==1) {ngrupo1=item; grupo1.gotoAndStop(item+1); grupo1.visible=true;}
			else if (grupo==2) {ngrupo2=item; grupo2.gotoAndStop(item+1); grupo2.visible=true;}
			
			// descartar items not colocados
			naranja.reset(ngrupo0);
			zanahoria.reset(ngrupo0);
			kiwi.reset(ngrupo0);
			papaya.reset(ngrupo1);
			manzana.reset(ngrupo1);
			melon.reset(ngrupo1);
			platano.reset(ngrupo2);
			leche.reset(ngrupo2);
			
			if (ngrupo0!=-1 && ngrupo1!=-1 && ngrupo2!=-1) {
				if (!bLicuar.visible) {
					bLicuar.visible=true;
					var s:Sound=new sLicuar();
					s.play();
					bLicuar.addEventListener(MouseEvent.CLICK, bLicuarClick);
				}
				//jugando=false;
				//setTimeout(function(){estado(3);},3000);
			}
		}
		
		public function bLicuarClick(e) {
			if (!jugando) return;
			jugando=false;
			var s:Sound=new sLicuar();
			s.play();
			estado(3);
			//setTimeout(function(){estado(3);},500);
		}
		
		public function bJugarClick(e) {
			var s:Sound=new sLicuar();
			s.play();
			estado(2);
			//setTimeout(function(){estado(2);},500);
		}
		
		public function reset() {
			clearTimeout(resetTime);
			estado(1);
		}
		
	} // class
} // package
