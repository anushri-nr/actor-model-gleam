import gleam/erlang/process

pub type WorkerMsg {
  AssignRange(
    start: Int,
    end: Int,
    k: Int,
    reply_with: process.Subject(BossMsg),
  )
  Terminate
}

pub type BossMsg {
  Start(n: Int, k: Int, boss_subject: process.Subject(BossMsg))
  WorkerResult(result: List(Int))
}
