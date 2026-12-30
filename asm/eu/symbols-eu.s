@ EU Thumb function symbols (STT_FUNC with Thumb bit set so ld emits direct BL)
	.macro eu_thumb_func name, addr
	.global \name
	.type \name, %function
	.set \name, (\addr) | 1
	.endm

	eu_thumb_func AgbMain, 0x080370B0
	eu_thumb_func sub_08011550, 0x080115B4
	eu_thumb_func sub_0801156C, 0x080115D0
	eu_thumb_func sub_08011588, 0x080115EC
	eu_thumb_func sub_080115B4, 0x08011618
	eu_thumb_func sub_080115E0, 0x08011644
	eu_thumb_func sub_080115F8, 0x0801165C
	eu_thumb_func sub_08011610, 0x08011674
	eu_thumb_func sub_0801163C, 0x080116A0
	eu_thumb_func Decompress, 0x08011D10
	eu_thumb_func sub_08012358, 0x080123BC
	eu_thumb_func sub_0801237C, 0x080123E0
	eu_thumb_func sub_08012C58, 0x08012CBC
	eu_thumb_func sub_08013098, 0x080130FC
	eu_thumb_func sub_080130B0, 0x08013114
	eu_thumb_func sub_080135A4, 0x08013608
	eu_thumb_func ApplyPaletteExt, 0x0801367C
	eu_thumb_func sub_080136C4, 0x08013728
	eu_thumb_func sub_080137AC, 0x08013810
	eu_thumb_func sub_080139C4, 0x08013A28
	eu_thumb_func sub_08014E44, 0x08014ED8
	eu_thumb_func sub_080152C0, 0x08015354
	eu_thumb_func sub_08015BD0, 0x08015C64
	eu_thumb_func sub_0801BD00, 0x0801BDF0
	eu_thumb_func PutSprite, 0x0801BFAC
	eu_thumb_func PutSpriteExt, 0x0801BFEC
	eu_thumb_func SetObjAffine, 0x0801E1F8
	eu_thumb_func sub_08030ED4, 0x08031130
	eu_thumb_func sub_0803B18C, 0x0803B524
	eu_thumb_func sub_0803B4DC, 0x0803B874
	eu_thumb_func sub_0803B524, 0x0803B8BC
	eu_thumb_func sub_0803B5A4, 0x0803B93C
	eu_thumb_func sub_0803B5E8, 0x0803B980
	eu_thumb_func sub_08063994, 0x0806408C
	eu_thumb_func sub_0806A454, 0x0806ABC8
	eu_thumb_func sub_080718F0, 0x080721C8
	eu_thumb_func sub_08072C40, 0x08073518
	eu_thumb_func Interpolate, 0x08074B14
	eu_thumb_func Div, 0x0808B584
