// Full screen for Hot Wreck: hides the address bar. The game asks hotWreckScreen.mode() and calls toggle().
// The whole page goes full screen, not only the picture, so that sideways.js keeps working.
(function () {
	const page = document.documentElement, ask = page.requestFullscreen || page.webkitRequestFullscreen;
	const now = () => document.fullscreenElement || document.webkitFullscreenElement;
	// opened from an icon on the phone's home screen: there is no address bar to hide
	const app = () => navigator.standalone === true || matchMedia('(display-mode: standalone)').matches || (matchMedia('(display-mode: fullscreen)').matches && !now());
	const iphone = /iPhone|iPod/.test(navigator.userAgent);
	window.hotWreckScreen = {
		// "on", "off", "app" (nothing to hide) or "help" (iPhones only allow it from the home screen)
		mode: () => (now() ? 'on' : app() ? 'app' : ask && !iphone ? 'off' : 'help'),
		toggle() {
			if (now()) { (document.exitFullscreen || document.webkitExitFullscreen).call(document); return; }
			if (!ask) return;
			Promise.resolve(ask.call(page, { navigationUI: 'hide' }))
				.then(() => screen.orientation && screen.orientation.lock && matchMedia('(pointer: coarse)').matches ? screen.orientation.lock('landscape') : null)
				.catch(() => {}); // some phones cannot turn the screen: sideways.js turns the game instead
		},
	};
})();
