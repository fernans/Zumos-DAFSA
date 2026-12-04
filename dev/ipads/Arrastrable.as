package  {
	
	import flash.display.MovieClip;
	import flash.events.MouseEvent;
	import flash.events.Event;
	import flash.media.Sound;
	
	
	public class Arrastrable extends MovieClip {
		
		public var origen:Object={x:0, y:0};
		public var grupo:Number=0;
		public var item:Number=0;
		public var app:Zumos=null;
		
		public function Arrastrable() {
			// constructor code
			addEventListener(MouseEvent.MOUSE_DOWN, iDrag);
			addEventListener(MouseEvent.MOUSE_UP, eDrag);
			addEventListener(MouseEvent.CLICK, setItem);
		}
		
		public function config(grupo, item, app) {
			gotoAndStop((grupo*3+item)+1);
			origen.x=this.x;
			origen.y=this.y;
			this.grupo=grupo;
			this.item=item;
			this.app=app;
		}
		
		public function iDrag(e:MouseEvent) {
			if (app.jugando && this.visible) {
				this.startDrag();
				var s:Sound=new sCoger();
				s.play();
			}
		}
		public function eDrag(e:MouseEvent) {
			if (this.visible) {
				this.stopDrag();
				setItem();
			}
		}
		
		public function setItem(e:Event=null) {
			if (app.jugando && this.visible) {
				this.visible=false;
				app.setItem(grupo,item);
				var s:Sound=new sSoltar();
				s.play();
			}
		}
		
		public function reset(item:Number) {
			if (this.item!=item) {
				this.visible=true;
				this.x=origen.x;
				this.y=origen.y;
			}
		}

	}
	
}
