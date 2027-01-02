// Offline Windows x64 updater for Echoes of Santa Mônica.
// Only verified game data is read from the old edition. No registry, shell,
// network, saved games, configuration or existing executables are changed.
package main

import (
	"archive/zip"
	"bytes"
	"compress/zlib"
	"crypto/sha256"
	_ "embed"
	"encoding/binary"
	"errors"
	"io"
	"os"
	"path/filepath"
	"runtime"
	"strconv"
	"strings"
	"syscall"
	"unicode/utf16"
	"unsafe"
)

//go:embed ecos.delta
var recipe []byte

const title = "Ecos de Santa Mônica   •   Ato I   /   1.6.0"
const maxZip = 190 * 1024 * 1024

var badRecipe = errors.New("A atualização está incompleta. Baixe o ZIP da atualização novamente e extraia todos os arquivos.")
var badOriginal = errors.New("Não reconheci esta edição do jogo. Escolha o executável original ou a primeira parte .001. Se o jogo foi alterado ou faltar algum arquivo, use o ZIP completo da versão 1.6.0.")
var incomplete = errors.New("Não consegui ler o pacote do jogo. Deixe todas as partes antigas na mesma pasta, com os nomes originais, e selecione a .001. Você também pode selecionar o executável já extraído.")
var blocked = errors.New("Não consegui gravar a nova cópia. Extraia a atualização em uma pasta sua, como Downloads, e deixe pelo menos 400 MB livres.")
var exists = errors.New("Já existe conteúdo na pasta Ecos-1.6.0. Seus arquivos foram preservados. Extraia a atualização em outra pasta vazia para gerar uma nova cópia.")

type version struct {
	Size uint32
	Hash [32]byte
}

type plan struct {
	result    version
	originals []version
	commands  []byte
}

func readPlan(data []byte) (*plan, error) {
	if len(data) < 48 || string(data[:8]) != "ECOS12D2" {
		return nil, badRecipe
	}
	count := binary.LittleEndian.Uint32(data[8:12])
	if count == 0 || count > 8 || len(data) <= 48+36*int(count) {
		return nil, badRecipe
	}
	p := &plan{originals: make([]version, count)}
	r := bytes.NewReader(data[12:])
	if binary.Read(r, binary.LittleEndian, &p.result) != nil || p.result.Size < 80 || p.result.Size > 1<<30 {
		return nil, badRecipe
	}
	if binary.Read(r, binary.LittleEndian, p.originals) != nil {
		return nil, badRecipe
	}
	for _, item := range p.originals {
		if item.Size < 80 || item.Size > 1<<30 {
			return nil, badRecipe
		}
	}
	p.commands = data[len(data)-r.Len():]
	return p, nil
}

func (p *plan) accepts(size int64) bool {
	for _, v := range p.originals {
		if size == int64(v.Size) {
			return true
		}
	}
	return false
}

func (p *plan) identify(r io.ReaderAt, size int64) int {
	if !p.accepts(size) {
		return -1
	}
	h := sha256.New()
	if n, err := io.Copy(h, io.NewSectionReader(r, 0, size)); err != nil || n != size {
		return -1
	}
	sum := h.Sum(nil)
	for i, v := range p.originals {
		if size == int64(v.Size) && bytes.Equal(v.Hash[:], sum) {
			return i
		}
	}
	return -1
}

// Join numbered ZIP volumes in memory. The original archives are never
// extracted to disk and no paths supplied by a ZIP entry are used as output.
func (p *plan) archive(filename string) (*bytes.Reader, error) {
	pieces := []string{filename}
	if strings.EqualFold(filepath.Ext(filename), ".001") {
		for i := 2; i <= 8; i++ {
			next := filename[:len(filename)-1] + strconv.Itoa(i)
			if _, err := os.Stat(next); os.IsNotExist(err) {
				break
			}
			pieces = append(pieces, next)
		}
		if len(pieces) < 2 {
			return nil, incomplete
		}
	}
	var total int64
	sizes := make([]int64, len(pieces))
	for i, path := range pieces {
		info, err := os.Stat(path)
		if err != nil || !info.Mode().IsRegular() || info.Size() <= 0 || info.Size() > maxZip-total {
			return nil, incomplete
		}
		sizes[i] = info.Size()
		total += info.Size()
	}
	block := make([]byte, total)
	start := int64(0)
	for i, path := range pieces {
		f, err := os.Open(path)
		if err != nil {
			return nil, incomplete
		}
		_, err = io.ReadFull(f, block[start:start+sizes[i]])
		f.Close()
		if err != nil {
			return nil, incomplete
		}
		start += sizes[i]
	}
	z, err := zip.NewReader(bytes.NewReader(block), total)
	if err != nil {
		return nil, incomplete
	}
	for _, entry := range z.File {
		if entry.UncompressedSize64 > 1<<30 || !p.accepts(int64(entry.UncompressedSize64)) || !strings.EqualFold(filepath.Ext(entry.Name), ".exe") {
			continue
		}
		stream, err := entry.Open()
		if err != nil {
			return nil, incomplete
		}
		game := make([]byte, int(entry.UncompressedSize64))
		_, err = io.ReadFull(stream, game)
		var tail [1]byte
		n, end := stream.Read(tail[:])
		stream.Close()
		if err != nil || n != 0 || end != io.EOF {
			return nil, incomplete
		}
		return bytes.NewReader(game), nil
	}
	return nil, badOriginal
}

func word(r io.Reader) (uint32, error) {
	var b [4]byte
	if _, err := io.ReadFull(r, b[:]); err != nil {
		return 0, badRecipe
	}
	return binary.LittleEndian.Uint32(b[:]), nil
}

func (p *plan) reconstruct(origin io.ReaderAt, index int, out io.Writer) error {
	raw := bytes.NewReader(p.commands)
	r, err := zlib.NewReader(raw)
	if err != nil {
		return badRecipe
	}
	defer r.Close()
	hash := sha256.New()
	writer := io.MultiWriter(out, hash)
	remaining := int64(p.result.Size)
	for {
		token, err := word(r)
		if err != nil {
			return badRecipe
		}
		if token == 0 {
			break
		}
		length := int64(token & 0x7fffffff)
		if length <= 0 || length > remaining {
			return badRecipe
		}
		var src io.Reader = r
		if token&0x80000000 == 0 {
			for i := range p.originals {
				offset, err := word(r)
				if err != nil || int64(offset)+length > int64(p.originals[i].Size) {
					return badRecipe
				}
				if i == index {
					src = io.NewSectionReader(origin, int64(offset), length)
				}
			}
		}
		if n, err := io.CopyN(writer, src, length); err != nil || n != length {
			if errors.Is(err, io.ErrUnexpectedEOF) || errors.Is(err, io.EOF) {
				return badRecipe
			}
			return blocked
		}
		remaining -= length
	}
	var tail [1]byte
	n, end := r.Read(tail[:])
	if n != 0 || end != io.EOF || raw.Len() != 0 || remaining != 0 || !bytes.Equal(hash.Sum(nil), p.result.Hash[:]) {
		return badRecipe
	}
	return nil
}

func (p *plan) writeNew(origin io.ReaderAt, size int64, folder string) error {
	id := p.identify(origin, size)
	if id < 0 {
		return badOriginal
	}
	// The new game has its own folder. A leftover override.cfg in the old
	// game directory cannot override the new scene or menu.
	if err := os.Mkdir(folder, 0755); err != nil {
		if !os.IsExist(err) {
			return blocked
		}
		info, err := os.Lstat(folder)
		if err != nil || !info.IsDir() || info.Mode()&os.ModeSymlink != 0 {
			return exists
		}
		items, err := os.ReadDir(folder)
		if err != nil || len(items) != 0 {
			return exists
		}
	}
	out, err := os.CreateTemp(folder, "Montando-*.tmp")
	if err != nil {
		return blocked
	}
	path := out.Name()
	defer func() { out.Close(); os.Remove(path) }()
	if err = p.reconstruct(origin, id, out); err != nil {
		return err
	}
	if out.Sync() != nil || out.Close() != nil {
		return blocked
	}
	oldName, err := syscall.UTF16PtrFromString(path)
	if err != nil {
		return blocked
	}
	newName, err := syscall.UTF16PtrFromString(filepath.Join(folder, "Ecos.exe"))
	if err != nil {
		return blocked
	}
	// MoveFileW without replacement never overwrites a file created between
	// validation and this final publication step.
	if err = syscall.MoveFile(oldName, newName); err != nil {
		return blocked
	}
	return nil
}

func (p *plan) apply(input, folder string) error {
	switch strings.ToLower(filepath.Ext(input)) {
	case ".exe":
		file, err := os.Open(input)
		if err != nil {
			return badOriginal
		}
		defer file.Close()
		info, err := file.Stat()
		if err != nil || !info.Mode().IsRegular() {
			return badOriginal
		}
		return p.writeNew(file, info.Size(), folder)
	case ".zip", ".001":
		r, err := p.archive(input)
		if err != nil {
			return err
		}
		return p.writeNew(r, r.Size(), folder)
	}
	return badOriginal
}

// Layout of OPENFILENAMEW for Windows x64.
type openFileName struct {
	Size                   uint32
	Owner, Instance        uintptr
	Filter, CustomFilter   *uint16
	CustomMax, FilterIndex uint32
	File                   *uint16
	MaxFile                uint32
	Name                   *uint16
	MaxName                uint32
	Initial, Title         *uint16
	Flags                  uint32
	Offset, Extension      uint16
	Default                *uint16
	Data, Hook             uintptr
	Template               *uint16
	Reserved               uintptr
	Reserved2, FlagsEx     uint32
}

func dialogProc(lib, proc string) *syscall.LazyProc {
	return syscall.NewLazyDLL(filepath.Join(os.Getenv("SystemRoot"), "System32", lib)).NewProc(proc)
}

func message(text string, isError bool) {
	body, _ := syscall.UTF16PtrFromString(text)
	caption, _ := syscall.UTF16PtrFromString(title)
	flags := uintptr(0x00010040)
	if isError {
		flags = 0x00010010
	}
	dialogProc("user32.dll", "MessageBoxW").Call(0, uintptr(unsafe.Pointer(body)), uintptr(unsafe.Pointer(caption)), flags)
}

func choose(multiple bool) (string, error) {
	var file [32768]uint16
	filter := utf16.Encode([]rune("Jogo antigo (*.exe, *.001, *.zip)\x00*.exe;*.001;*.zip\x00Executável do jogo\x00*.exe\x00Primeira parte do jogo\x00*.001\x00Pacote do jogo\x00*.zip\x00\x00"))
	tip := "Selecione o executável ou o ZIP original da versão anterior"
	if multiple {
		tip = "Selecione o jogo anterior • Echoes.exe, Ecos.exe, ZIP ou parte .001"
	}
	header, _ := syscall.UTF16PtrFromString(tip)
	req := openFileName{Filter: &filter[0], FilterIndex: 1, File: &file[0], MaxFile: uint32(len(file)), Title: header, Flags: 0x0208180c}
	req.Size = uint32(unsafe.Sizeof(req))
	ok, _, _ := dialogProc("comdlg32.dll", "GetOpenFileNameW").Call(uintptr(unsafe.Pointer(&req)))
	runtime.KeepAlive(&req)
	if ok == 0 {
		status, _, _ := dialogProc("comdlg32.dll", "CommDlgExtendedError").Call()
		if status != 0 {
			return "", errors.New("O Windows não abriu a janela de seleção. Extraia a atualização em uma pasta local antes de abrir.")
		}
		return "", nil
	}
	return syscall.UTF16ToString(file[:]), nil
}

func run() int {
	quiet := len(os.Args) == 3 && os.Args[1] == "--teste"
	report := func(err error) int {
		if !quiet {
			message(err.Error(), true)
		}
		switch err {
		case badOriginal, incomplete:
			return 2
		case exists:
			return 3
		case badRecipe:
			return 5
		default:
			return 4
		}
	}
	p, err := readPlan(recipe)
	if err != nil {
		return report(err)
	}
	me, err := os.Executable()
	if err != nil {
		return report(blocked)
	}
	folder := filepath.Join(filepath.Dir(me), "Ecos-1.6.0")
	var input string
	if quiet {
		input = os.Args[2]
	} else {
		input, err = choose(len(p.originals) > 1)
		if err != nil {
			return report(err)
		}
		if input == "" {
			return 0
		}
	}
	if err = p.apply(input, folder); err != nil {
		return report(err)
	}
	if !quiet {
		message("Ato I 1.6.0 pronto. Abra o novo jogo em\r\n\r\n"+filepath.Join(folder, "Ecos.exe")+"\r\n\r\nA versão anterior e os arquivos de progresso foram preservados.", false)
	}
	return 0
}

func main() {
	runtime.LockOSThread()
	os.Exit(run())
}
