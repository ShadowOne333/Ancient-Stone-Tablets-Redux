# 65816 opcodes for the generators in this folder: T (mnemonic, mode), length(), fmt() in asar syntax.
# 65816 opcode table: (mnemonic, mode). Modes:
# imp acc immm immx imm8 dp dpx dpy ind indx indy indl indly sr sry abs absx absy absl abslx rel rell absind absindx absindl blk
T={}
def d(op,mn,mode): T[op]=(mn,mode)
for base,mn in ((0x00,'ora'),(0x20,'and'),(0x40,'eor'),(0x60,'adc'),(0x80,'sta'),(0xA0,'lda'),(0xC0,'cmp'),(0xE0,'sbc')):
    for off,mode in ((1,'indx'),(3,'sr'),(5,'dp'),(7,'indl'),(9,'immm'),(0xD,'abs'),(0xF,'absl'),(0x11,'indy'),(0x12,'ind'),(0x13,'sry'),(0x15,'dpx'),(0x17,'indly'),(0x19,'absy'),(0x1D,'absx'),(0x1F,'abslx')):
        if mn=='sta' and off==9: continue
        d(base+off,mn,mode)
rest={0x00:('brk','imm8'),0x02:('cop','imm8'),0x04:('tsb','dp'),0x06:('asl','dp'),0x08:('php','imp'),0x0A:('asl','acc'),0x0B:('phd','imp'),0x0C:('tsb','abs'),0x0E:('asl','abs'),
0x10:('bpl','rel'),0x14:('trb','dp'),0x16:('asl','dpx'),0x18:('clc','imp'),0x1A:('inc','acc'),0x1B:('tcs','imp'),0x1C:('trb','abs'),0x1E:('asl','absx'),
0x20:('jsr','abs'),0x22:('jsl','absl'),0x24:('bit','dp'),0x26:('rol','dp'),0x28:('plp','imp'),0x2A:('rol','acc'),0x2B:('pld','imp'),0x2C:('bit','abs'),0x2E:('rol','abs'),
0x30:('bmi','rel'),0x34:('bit','dpx'),0x36:('rol','dpx'),0x38:('sec','imp'),0x3A:('dec','acc'),0x3B:('tsc','imp'),0x3C:('bit','absx'),0x3E:('rol','absx'),
0x40:('rti','imp'),0x42:('wdm','imp8'),0x44:('mvp','blk'),0x46:('lsr','dp'),0x48:('pha','imp'),0x4A:('lsr','acc'),0x4B:('phk','imp'),0x4C:('jmp','abs'),0x4E:('lsr','abs'),
0x50:('bvc','rel'),0x54:('mvn','blk'),0x56:('lsr','dpx'),0x58:('cli','imp'),0x5A:('phy','imp'),0x5B:('tcd','imp'),0x5C:('jml','absl'),0x5E:('lsr','absx'),
0x60:('rts','imp'),0x62:('per','rell'),0x64:('stz','dp'),0x66:('ror','dp'),0x68:('pla','imp'),0x6A:('ror','acc'),0x6B:('rtl','imp'),0x6C:('jmp','absind'),0x6E:('ror','abs'),
0x70:('bvs','rel'),0x74:('stz','dpx'),0x76:('ror','dpx'),0x78:('sei','imp'),0x7A:('ply','imp'),0x7B:('tdc','imp'),0x7C:('jmp','absindx'),0x7E:('ror','absx'),
0x80:('bra','rel'),0x82:('brl','rell'),0x84:('sty','dp'),0x86:('stx','dp'),0x88:('dey','imp'),0x89:('bit','immm'),0x8A:('txa','imp'),0x8B:('phb','imp'),0x8C:('sty','abs'),0x8E:('stx','abs'),
0x90:('bcc','rel'),0x94:('sty','dpx'),0x96:('stx','dpy'),0x98:('tya','imp'),0x9A:('txs','imp'),0x9B:('txy','imp'),0x9C:('stz','abs'),0x9E:('stz','absx'),
0xA0:('ldy','immx'),0xA2:('ldx','immx'),0xA4:('ldy','dp'),0xA6:('ldx','dp'),0xA8:('tay','imp'),0xAA:('tax','imp'),0xAB:('plb','imp'),0xAC:('ldy','abs'),0xAE:('ldx','abs'),
0xB0:('bcs','rel'),0xB4:('ldy','dpx'),0xB6:('ldx','dpy'),0xB8:('clv','imp'),0xBA:('tsx','imp'),0xBB:('tyx','imp'),0xBC:('ldy','absx'),0xBE:('ldx','absy'),
0xC0:('cpy','immx'),0xC2:('rep','imm8'),0xC4:('cpy','dp'),0xC6:('dec','dp'),0xC8:('iny','imp'),0xCA:('dex','imp'),0xCB:('wai','imp'),0xCC:('cpy','abs'),0xCE:('dec','abs'),
0xD0:('bne','rel'),0xD4:('pei','ind'),0xD6:('dec','dpx'),0xD8:('cld','imp'),0xDA:('phx','imp'),0xDB:('stp','imp'),0xDC:('jml','absindl'),0xDE:('dec','absx'),
0xE0:('cpx','immx'),0xE2:('sep','imm8'),0xE4:('cpx','dp'),0xE6:('inc','dp'),0xE8:('inx','imp'),0xEA:('nop','imp'),0xEB:('xba','imp'),0xEC:('cpx','abs'),0xEE:('inc','abs'),
0xF0:('beq','rel'),0xF4:('pea','abs'),0xF6:('inc','dpx'),0xF8:('sed','imp'),0xFA:('plx','imp'),0xFB:('xce','imp'),0xFC:('jsr','absindx'),0xFE:('inc','absx')}
for k,v in rest.items(): d(k,*v)
assert len(T)==256,len(T)
LEN={'imp':1,'acc':1,'imp8':2,'imm8':2,'dp':2,'dpx':2,'dpy':2,'ind':2,'indx':2,'indy':2,'indl':2,'indly':2,'sr':2,'sry':2,'abs':3,'absx':3,'absy':3,'absl':4,'abslx':4,
     'rel':2,'rell':3,'absind':3,'absindx':3,'absindl':3,'blk':3}
def length(op,m,x):
    mn,mode=T[op]
    if mode=='immm': return 2 if m else 3
    if mode=='immx': return 2 if x else 3
    return LEN[mode]
def fmt(op,b,pc,m,x,lab=lambda t:"L%04X"%t):
    """asar syntax with explicit operand sizes so reassembly is exact"""
    mn,mode=T[op]; v=int.from_bytes(b[1:],'little') if len(b)>1 else 0
    if mode in ('imp',): return mn
    if mode=='acc': return mn+' a'
    if mode=='imp8': return 'db $%02X,$%02X'%(b[0],b[1])        # wdm
    if mode=='imm8': return '%s #$%02X'%(mn,v)
    if mode=='immm': return '%s.%s #$%0*X'%(mn,'b' if m else 'w',2 if m else 4,v)
    if mode=='immx': return '%s.%s #$%0*X'%(mn,'b' if x else 'w',2 if x else 4,v)
    if mode=='dp': return '%s.b $%02X'%(mn,v)
    if mode=='dpx': return '%s.b $%02X,x'%(mn,v)
    if mode=='dpy': return '%s.b $%02X,y'%(mn,v)
    if mode=='ind': return ('pei ($%02X)'%v) if mn=='pei' else '%s.b ($%02X)'%(mn,v)
    if mode=='indx': return '%s.b ($%02X,x)'%(mn,v)
    if mode=='indy': return '%s.b ($%02X),y'%(mn,v)
    if mode=='indl': return '%s.b [$%02X]'%(mn,v)
    if mode=='indly': return '%s.b [$%02X],y'%(mn,v)
    if mode=='sr': return '%s.b $%02X,s'%(mn,v)
    if mode=='sry': return '%s.b ($%02X,s),y'%(mn,v)
    if mode=='abs': return '%s.w $%04X'%(mn,v)
    if mode=='absx': return '%s.w $%04X,x'%(mn,v)
    if mode=='absy': return '%s.w $%04X,y'%(mn,v)
    if mode=='absl': return '%s.l $%06X'%(mn,v)
    if mode=='abslx': return '%s.l $%06X,x'%(mn,v)
    if mode=='absind': return '%s ($%04X)'%(mn,v)
    if mode=='absindx': return '%s ($%04X,x)'%(mn,v)
    if mode=='absindl': return '%s [$%04X]'%(mn,v)
    if mode=='rel':
        t=(pc+2+((v^0x80)-0x80))&0xFFFF; return '%s %s'%(mn,lab(t))
    if mode=='rell':
        t=(pc+3+((v^0x8000)-0x8000))&0xFFFF; return '%s %s'%(mn,lab(t))
    if mode=='blk': return '%s $%02X,$%02X'%(mn,b[1],b[2])        # asar writes the operands in byte order
    raise Exception(mode)
