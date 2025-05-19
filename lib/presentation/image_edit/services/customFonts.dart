import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

List<TextStyle> customStyle = [
  // Your original fonts
  // GoogleFonts.tiroDevanagariHindi(),
  GoogleFonts.roboto(),
  GoogleFonts.roboto(fontWeight: FontWeight.w500), // Medium
  GoogleFonts.roboto(fontWeight: FontWeight.bold), // Bold
  GoogleFonts.lato(),
  GoogleFonts.lato(fontWeight: FontWeight.w900), // Black

  // Modern Sans-Serif
  GoogleFonts.openSans(),
  GoogleFonts.openSans(fontWeight: FontWeight.w600, fontStyle: FontStyle.italic), // SemiBold Italic
  GoogleFonts.montserrat(),
  GoogleFonts.montserratAlternates(fontWeight: FontWeight.w700), // Bold Alt
  GoogleFonts.poppins(fontWeight: FontWeight.w300), // Light
  GoogleFonts.poppins(fontWeight: FontWeight.w800), // ExtraBold
  GoogleFonts.raleway(fontWeight: FontWeight.w100), // Thin
  GoogleFonts.raleway(fontWeight: FontWeight.w900), // Black
  GoogleFonts.ubuntu(fontStyle: FontStyle.italic),
  GoogleFonts.nunitoSans(fontWeight: FontWeight.w200), // ExtraLight
  GoogleFonts.nunito(fontWeight: FontWeight.w700), // Bold
  GoogleFonts.workSans(fontWeight: FontWeight.w500), // Medium
  GoogleFonts.firaSans(fontWeight: FontWeight.w800), // ExtraBold
  GoogleFonts.dmSans(fontStyle: FontStyle.italic),

  // --- Serif & Elegant ---
  GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700), // Bold
  GoogleFonts.merriweather(fontWeight: FontWeight.w300), // Light
  GoogleFonts.bitter(fontWeight: FontWeight.w600), // SemiBold
  GoogleFonts.ptSerif(fontStyle: FontStyle.italic),
  GoogleFonts.crimsonPro(fontWeight: FontWeight.w200), // ExtraLight
  GoogleFonts.dmSerifDisplay(letterSpacing: 1.5), // Wider spacing
  GoogleFonts.baskervville(fontStyle: FontStyle.italic),
  GoogleFonts.ebGaramond(fontWeight: FontWeight.w500), // Medium
  GoogleFonts.notoSerif(fontWeight: FontWeight.bold),

  // --- Display/Decorative ---
  GoogleFonts.oswald(fontWeight: FontWeight.w300), // Light
  GoogleFonts.anton(letterSpacing: 2.0), // Wider
  GoogleFonts.bebasNeue(letterSpacing: 1.0), // Tight
  GoogleFonts.lobsterTwo(fontStyle: FontStyle.italic), // Lobster alternative
  GoogleFonts.patrickHand(fontSize: 24), // Larger default
  GoogleFonts.righteous(letterSpacing: 1.5),
  GoogleFonts.archivoBlack(),
  GoogleFonts.alfaSlabOne(),
  GoogleFonts.luckiestGuy(letterSpacing: 0.5),
  GoogleFonts.bungeeShade(), // Fun outline effect
  GoogleFonts.monoton(), // Retro display
  GoogleFonts.baloo2(fontWeight: FontWeight.w800), // Rounded fun

  // --- Handwriting/Script ---
  GoogleFonts.dancingScript(fontWeight: FontWeight.w700), // Bold
  GoogleFonts.indieFlower(),
  GoogleFonts.satisfy(fontSize: 22), // Larger
  GoogleFonts.caveat(fontWeight: FontWeight.w600), // SemiBold
  GoogleFonts.kalam(fontWeight: FontWeight.w300), // Light
  GoogleFonts.shadowsIntoLight(),
  GoogleFonts.amaticSc(fontWeight: FontWeight.w700), // Bold
  GoogleFonts.pacifico(),
  GoogleFonts.coveredByYourGrace(),
  GoogleFonts.handlee(),
  GoogleFonts.permanentMarker(),
  GoogleFonts.homemadeApple(),
  GoogleFonts.zeyada(), // Delicate script
  GoogleFonts.mrDafoe(), // Elegant calligraphy
  GoogleFonts.redressed(), // Brush-style

  // --- Monospace ---
  GoogleFonts.robotoMono(fontWeight: FontWeight.w100), // Thin
  GoogleFonts.sourceCodePro(fontWeight: FontWeight.w600), // SemiBold
  GoogleFonts.firaCode(fontWeight: FontWeight.w300), // Light
  GoogleFonts.inconsolata(fontWeight: FontWeight.w900), // Black
  GoogleFonts.spaceMono(fontStyle: FontStyle.italic),
  GoogleFonts.courierPrime(),
  GoogleFonts.jetBrainsMono(fontWeight: FontWeight.w500), // Medium

  // --- Fun/Unique ---
  GoogleFonts.comicNeue(fontStyle: FontStyle.italic), // Italic
  GoogleFonts.rubikMonoOne(), // Ultra-bold
  GoogleFonts.quicksand(fontWeight: FontWeight.w500), // Medium
  GoogleFonts.bungee(),
  GoogleFonts.creepster(),
  GoogleFonts.leckerliOne(),
  GoogleFonts.sigmarOne(),
  GoogleFonts.specialElite(), // Typewriter
  GoogleFonts.loveYaLikeASister(), // Playful

  // --- International ---
  GoogleFonts.notoSans(fontWeight: FontWeight.w700), // Bold
  GoogleFonts.arvo(fontStyle: FontStyle.italic),
  GoogleFonts.tinos(fontWeight: FontWeight.w700),
  GoogleFonts.mukta(fontWeight: FontWeight.w800), // ExtraBold
  GoogleFonts.palanquin(fontWeight: FontWeight.w300), // Light

  // --- Additional Decorative Fonts ---
  GoogleFonts.cinzelDecorative(fontWeight: FontWeight.w700), // Ornate serif
  GoogleFonts.fascinate(), // Bold display
  GoogleFonts.fascinateInline(), // Inline version
  GoogleFonts.kranky(), // Fun irregular
  GoogleFonts.modak(), // Bold rounded
  GoogleFonts.plaster(), // Textured look
  GoogleFonts.ruslanDisplay(), // Ornate display
  GoogleFonts.smokum(), // Western style
  GoogleFonts.titanOne(), // Bold rounded
  GoogleFonts.vampiroOne(), // Halloween themed
  GoogleFonts.wallpoet(), // Geometric display

  // --- Additional Cursive/Script Fonts ---
  GoogleFonts.alexBrush(), // Elegant script
  GoogleFonts.allura(), // Flowing script
  GoogleFonts.arsenal(fontStyle: FontStyle.italic), // Modern cursive
  GoogleFonts.balsamiqSans(fontStyle: FontStyle.italic), // Fun handwriting
  GoogleFonts.calligraffitti(), // Casual handwriting
  GoogleFonts.cedarvilleCursive(), // Personal handwriting
  GoogleFonts.charm(fontWeight: FontWeight.w700), // Thai-inspired script
  GoogleFonts.cherrySwash(fontWeight: FontWeight.w700), // Playful script
  GoogleFonts.damion(), // Signature style
  GoogleFonts.dawningOfANewDay(), // Natural handwriting
  GoogleFonts.devonshire(), // Calligraphic
  GoogleFonts.eagleLake(), // Medieval script
  GoogleFonts.festive(), // Celebration script
  GoogleFonts.fondamento(fontStyle: FontStyle.italic), // Calligraphic italic
  GoogleFonts.gloriaHallelujah(), // Cheerful handwriting
  GoogleFonts.grandHotel(), // Elegant script
  GoogleFonts.greatVibes(), // Wedding invitation style
  GoogleFonts.italianno(), // Renaissance script
  GoogleFonts.justMeAgainDownHere(), // Casual handwriting
  GoogleFonts.kaushanScript(), // Modern script
  GoogleFonts.laila(fontWeight: FontWeight.w500), // Elegant script
  GoogleFonts.liuJianMaoCao(), // Chinese calligraphy
  GoogleFonts.lobster(), // Popular script
  GoogleFonts.marckScript(), // Smooth script
  GoogleFonts.meddon(), // Signature style
  GoogleFonts.merienda(fontWeight: FontWeight.w700), // Rounded script
  GoogleFonts.mitr(fontWeight: FontWeight.w300), // Thai cursive
  GoogleFonts.mogra(), // Rounded script
  GoogleFonts.monsieurLaDoulaise(), // French calligraphy
  GoogleFonts.moonDance(), // Modern script
  GoogleFonts.mrsSheppards(), // Ornate script
  GoogleFonts.niconne(), // Elegant script
  GoogleFonts.norican(), // Smooth script
  GoogleFonts.parisienne(), // French script
  GoogleFonts.passionOne(fontWeight: FontWeight.w700), // Bold script
  GoogleFonts.petitFormalScript(), // Formal script
  GoogleFonts.pinyonScript(), // Wedding script
  GoogleFonts.playball(), // Casual script
  GoogleFonts.qwigley(), // Thin script
  GoogleFonts.rancho(), // Western script
  GoogleFonts.ribeye(), // Fun script
  GoogleFonts.rozhaOne(), // Bold script
  GoogleFonts.sacramento(), // Delicate script
  GoogleFonts.sansitaSwashed(fontWeight: FontWeight.w500), // Modern script
  GoogleFonts.sevillana(), // Spanish script
  GoogleFonts.sniglet(fontWeight: FontWeight.w800), // Rounded script
  GoogleFonts.sriracha(), // Thai script
  GoogleFonts.stalemate(), // Casual script
  GoogleFonts.tangerine(fontWeight: FontWeight.w700), // Elegant script
  GoogleFonts.telex(), // Elegant sans
  GoogleFonts.tomorrow(fontStyle: FontStyle.italic), // Futuristic italic
  GoogleFonts.waitingForTheSunrise(), // Natural handwriting
  GoogleFonts.yellowtail(), // Modern script

  // --- Additional Artistic Fonts ---
  GoogleFonts.akayaTelivigala(), // South Indian script
  GoogleFonts.bangers(), // Comic book style
  GoogleFonts.berkshireSwash(), // Swash caps
  GoogleFonts.blackAndWhitePicture(), // Sketch style
  GoogleFonts.bonbon(), // Sweet script
  GoogleFonts.butcherman(), // Horror style
  GoogleFonts.cabin(fontWeight: FontWeight.w600, fontStyle: FontStyle.italic), // Modern serif
  GoogleFonts.cairoPlay(fontWeight: FontWeight.w700), // Arabic inspired
  GoogleFonts.carattere(), // Flowing script
  GoogleFonts.chicle(), // Bubble style
  GoogleFonts.coiny(), // Rounded display
  GoogleFonts.cormorantUpright(fontWeight: FontWeight.w700), // Elegant serif
  GoogleFonts.crushed(), // Compressed display
  GoogleFonts.diplomata(), // Ornate display
  GoogleFonts.elsie(fontWeight: FontWeight.w900), // Decorative serif
  GoogleFonts.emilysCandy(), // Playful display
  GoogleFonts.engagement(), // Wedding script
  GoogleFonts.eater(), // Monster theme
  GoogleFonts.freehand(), // Natural script
  GoogleFonts.freckleFace(), // Fun display
  GoogleFonts.frederickaTheGreat(), // Chalkboard style
  GoogleFonts.frijole(), // Bold display
  GoogleFonts.gamjaFlower(), // Korean handwriting
  GoogleFonts.gochiHand(), // Japanese handwriting
  GoogleFonts.hanalei(), // Hawaiian theme
  GoogleFonts.inspiration(), // Flowing script
  GoogleFonts.irishGrover(), // Celtic style
  GoogleFonts.jollyLodger(), // Pirate theme
  GoogleFonts.julee(), // Casual handwriting
  GoogleFonts.kenia(), // African inspired
  GoogleFonts.kiteOne(), // Light display
  GoogleFonts.kurale(), // Elegant serif
  GoogleFonts.lacquer(), // Glossy effect
  GoogleFonts.lemonada(fontWeight: FontWeight.w600), // Arabic cursive
  GoogleFonts.lilyScriptOne(), // Flowing script
  GoogleFonts.longCang(), // Chinese calligraphy
  GoogleFonts.macondo(), // Fantasy script
  GoogleFonts.marhey(fontWeight: FontWeight.w500), // Arabic display
  GoogleFonts.markaziText(fontWeight: FontWeight.w500), // Arabic serif
  GoogleFonts.metamorphous(), // Fantasy display
  GoogleFonts.milonga(), // Tango script
  GoogleFonts.miltonian(), // Circus style
  GoogleFonts.nabla(), // 3D effect
  GoogleFonts.nerkoOne(), // Rounded display
  GoogleFonts.newRocker(), // Rock band style
  GoogleFonts.novaScript(), // Modern script
  GoogleFonts.oldStandardTt(fontStyle: FontStyle.italic), // Classic italic
  GoogleFonts.ooohBaby(), // Baby script
  GoogleFonts.oregano(fontStyle: FontStyle.italic), // Italic script
  GoogleFonts.paytoneOne(), // Bold display
  GoogleFonts.peralta(), // Mexican style
  GoogleFonts.ribeye(fontWeight: FontWeight.w700), // Bold script
  GoogleFonts.risque(), // Playful display
  GoogleFonts.rocknRollOne(), // Rock themed
  GoogleFonts.romanesco(), // Calligraphic
  GoogleFonts.rougeScript(), // Wedding script
  GoogleFonts.rubikBeastly(), // Monster theme
  GoogleFonts.rubikWetPaint(), // Wet paint effect
  GoogleFonts.ruslanDisplay(), // Russian display
  GoogleFonts.sail(), // Nautical script
  GoogleFonts.saira(fontWeight: FontWeight.w100), // Ultra thin
  GoogleFonts.sairaStencilOne(), // Stencil display
  GoogleFonts.sancreek(), // Western style
  GoogleFonts.schoolbell(), // Childlike handwriting
  GoogleFonts.seaweedScript(), // Flowing script
  GoogleFonts.shantellSans(fontStyle: FontStyle.italic), // Playful sans
  GoogleFonts.silkscreen(), // Pixel style
  GoogleFonts.skranji(fontWeight: FontWeight.w700), // Bold display
  GoogleFonts.slackey(), // Casual display
  GoogleFonts.solitreo(), // Hebrew script
  GoogleFonts.spirax(), // Fantasy script
  GoogleFonts.stintUltraExpanded(), // Wide display
  GoogleFonts.unkempt(fontWeight: FontWeight.w700), // Messy display
  GoogleFonts.vazirmatn(fontWeight: FontWeight.w700), // Persian display
  GoogleFonts.vt323(), // Terminal font
  GoogleFonts.warnes(), // Neon effect
  GoogleFonts.waterBrush(), // Water paint effect
  GoogleFonts.wellfleet(), // Nautical display
  GoogleFonts.whisper(), // Delicate script
  GoogleFonts.yeonSung(), // Korean script
  GoogleFonts.zenKurenaido(), // Japanese script
  GoogleFonts.zillaSlab(fontWeight: FontWeight.w700), // Bold slab serif
];