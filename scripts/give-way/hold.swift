// hold.swift: sets GPU memory aside, as a game does, for GM3 (docs/plans/give-way.md, section 8). Each line on its standard
// input is how many MiB it should hold from now on, up to the bound given as its argument; it says `held N` with what Metal
// counts for it once that is so. It gives all of it back when its input ends.
import Metal

let bound = Int(CommandLine.arguments.dropFirst().first ?? "") ?? 0
guard bound > 0, let gpu = MTLCreateSystemDefaultDevice() else { print("usage: hold BOUND-MIB"); exit(2) }
let step = 64
var held: [MTLBuffer] = []
let has = { gpu.currentAllocatedSize >> 20 }  // by Metal's own count: without the pool below, a buffer let go stays held
setvbuf(stdout, nil, _IOLBF, 0)
while let line = readLine() {
  guard let want = Int(line), want >= 0, want <= bound else { print("refused"); continue }
  autoreleasepool {
    while held.count * step > want { held.removeLast() }
  }
  autoreleasepool {
    while (held.count + 1) * step <= want, has() < bound {
      guard let b = gpu.makeBuffer(length: step << 20, options: .storageModeShared) else { print("no more"); break }
      memset(b.contents(), 1, b.length)
      held.append(b)
    }
  }
  print("held \(has())")
}
