import argv
import boss
import gleam/erlang/process.{type Pid}
import gleam/int
import gleam/io
import gleam/otp/actor
import messages.{Start}

pub fn main() {
  case argv.load().arguments {
    [n_str, k_str] -> {
      case int.parse(n_str), int.parse(k_str) {
        Ok(n), Ok(k) -> {
          let initial_state =
            boss.BossState([], [], 0, 0, k, [], process.new_subject())
          let assert Ok(boss_actor) =
            actor.new(initial_state)
            |> actor.on_message(boss.handle)
            |> actor.start
          let boss_subject = boss_actor.data
          actor.send(boss_subject, Start(n, k, boss_subject))
          // keep main alive while boss and workers finish
          wait(boss_actor.pid)
        }
        _, _ ->
          io.println(
            "Invalid N or K. Both numbers must be integers. Usage: lukas N K",
          )
      }
    }
    _ -> io.println("Usage: lukas N K")
  }
}

fn wait(boss_pid: Pid) {
  case process.is_alive(boss_pid) {
    False -> Nil
    True -> wait(boss_pid)
  }
}
// import argv
// import gleam/float
// import gleam/int
// import gleam/io
// import gleam/list

// pub fn sum_squares(n: Int) -> Int {
//   case n < 1 {
//     True -> 0
//     False -> n * { n + 1 } * { 2 * n + 1 } / 6
//   }
// }

// pub fn sum_consecutive_squares(x: Int, k: Int) -> Int {
//   sum_squares(x + k - 1) - sum_squares(x - 1)
// }

// pub fn is_perfect_square(n: Int) -> Bool {
//   case int.square_root(n) {
//     Ok(root) -> {
//       let truncated = float.truncate(root)
//       truncated * truncated == n
//     }
//     Error(_) -> False
//   }
// }

// pub fn test_block (start: Int, stop: Int, k: Int) -> List(Int) {
//   list.range(start, stop)
//   |> list.filter(fn(x) { is_perfect_square(sum_consecutive_squares(x, k)) })
// }

// pub fn main() {
//   case argv.load().arguments {
//     [n_str, k_str] -> {
//       case int.parse(n_str), int.parse(k_str) {
//         Ok(n), Ok(k) -> {
//           let results = test_block(1, n, k)
//           list.each(results, fn(x) {
//             io.println(int.to_string(x))
//           })
//         }
//         _, _ -> io.println("Invalid N or K. Both numbers must be integers. Usage: lukas N K")
//       }
//     }
//     _ -> io.println("Usage: lukas N K")
//   }
// }
