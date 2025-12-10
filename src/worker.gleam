import gleam/float
import gleam/int
import gleam/list
import gleam/otp/actor
import messages.{type WorkerMsg, AssignRange, Terminate, WorkerResult}

pub fn handle(state: Nil, msg: WorkerMsg) -> actor.Next(Nil, WorkerMsg) {
  case msg {
    AssignRange(start, end, k, boss_subject) -> {
      let valid_starts = find_valid_starts(start, end, k)
      actor.send(boss_subject, WorkerResult(valid_starts))
      actor.continue(state)
    }
    Terminate -> {
      actor.stop()
    }
  }
}

// Sum of squares by formula
pub fn sum_squares(n: Int) -> Int {
  case n < 1 {
    True -> 0
    False -> n * { n + 1 } * { 2 * n + 1 } / 6
  }
}

pub fn sum_consecutive_squares(x: Int, k: Int) -> Int {
  sum_squares(x + k - 1) - sum_squares(x - 1)
}

// Check for perfect square
pub fn is_perfect_square(n: Int) -> Bool {
  case int.square_root(n) {
    Ok(root) -> {
      let truncated = float.truncate(root)
      truncated * truncated == n
    }
    Error(_) -> False
  }
}

// Find valid start points in range chunk
pub fn find_valid_starts(start: Int, stop: Int, k: Int) -> List(Int) {
  list.range(start, stop)
  |> list.filter(fn(x) { is_perfect_square(sum_consecutive_squares(x, k)) })
}
