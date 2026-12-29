// Hot Wreck is always played sideways. Phone browsers do not let a page turn the screen (iPhones never do),
// so while a phone is held upright the page itself is turned a quarter turn, and so is every touch.
// Turn the phone and the browser goes sideways by itself: then nothing here is needed, and it steps aside.
(function () {
	const real = {};
	for (const k of ['innerWidth', 'innerHeight']) {
		const d = Object.getOwnPropertyDescriptor(window, k) || Object.getOwnPropertyDescriptor(Window.prototype, k);
		real[k] = () => d.get.call(window);
	}
	const phone = matchMedia('(pointer: coarse)');
	const turned = () => phone.matches && real.innerHeight() > real.innerWidth();

	// the game asks how big the page is: swap the sides
	Object.defineProperty(window, 'innerWidth', { configurable: true, get: () => (turned() ? real.innerHeight() : real.innerWidth()) });
	Object.defineProperty(window, 'innerHeight', { configurable: true, get: () => (turned() ? real.innerWidth() : real.innerHeight()) });

	// the game asks where a finger is: turn the spot back
	for (const type of [window.Touch, window.MouseEvent]) {
		if (!type) continue;
		const x = Object.getOwnPropertyDescriptor(type.prototype, 'clientX').get, y = Object.getOwnPropertyDescriptor(type.prototype, 'clientY').get;
		Object.defineProperty(type.prototype, 'clientX', { configurable: true, get() { return turned() ? y.call(this) : x.call(this); } });
		Object.defineProperty(type.prototype, 'clientY', { configurable: true, get() { return turned() ? real.innerWidth() - x.call(this) : y.call(this); } });
	}

	function fit() {
		const canvas = document.getElementById('canvas'), status = document.getElementById('status'), on = turned();
		if (!canvas) return;
		canvas.getBoundingClientRect = on ? () => new DOMRect(0, 0, canvas.offsetWidth, canvas.offsetHeight) : Element.prototype.getBoundingClientRect;
		for (const e of [canvas, status]) {
			if (!e) continue;
			e.style.transformOrigin = '0 0';
			e.style.transform = on ? `translate(${real.innerWidth()}px, 0) rotate(90deg)` : '';
		}
		if (status) {
			status.style.right = status.style.bottom = on ? 'auto' : '';
			status.style.width = on ? `${window.innerWidth}px` : '';
			status.style.height = on ? `${window.innerHeight}px` : '';
		}
	}
	const style = document.createElement('style');
	style.textContent = 'html, body { position: fixed; inset: 0; width: 100%; height: 100%; overflow: hidden; } #canvas { position: absolute; left: 0; top: 0; }';
	document.head.appendChild(style);
	document.addEventListener('DOMContentLoaded', fit);
	window.addEventListener('resize', fit);
	phone.addEventListener('change', fit);
})();
