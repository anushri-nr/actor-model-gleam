import gleam/erlang/process
import gleam/int
import gleam/io
import gleam/list
import gleam/otp/actor
import messages.{type BossMsg, AssignRange, Start, Terminate, WorkerResult}
import worker

pub type BossState {
  BossState(
    workers: List(process.Subject(messages.WorkerMsg)),
    work_units: List(#(Int, Int)),
    requests_sent: Int,
    results_received: Int,
    k: Int,
    result: List(Int),
    boss_subject: process.Subject(BossMsg),
  )
}

pub fn handle(state: BossState, msg: BossMsg) -> actor.Next(BossState, BossMsg) {
  case msg {
    Start(n, k, boss_subj) -> {
      let work_unit_size = case n {
        n if n <= 1_000_000 -> 10
        n if n > 1_000_000 && n <= 10_000_000 -> 1000
        n if n > 10_000_000 && n <= 10_000_000_000 -> 10_000
        _ -> 100_000
      }

      let work_unit_size = case { work_unit_size } {
        work_unit_size if work_unit_size < k -> k
        _ -> work_unit_size
      }

      let work_units = create_work_units(n, work_unit_size)
      let worker_count = {
        n / work_unit_size
      }

      let workers =
        list.range(1, worker_count)
        |> list.map(fn(_) {
          let assert Ok(w) =
            actor.new(Nil)
            |> actor.on_message(worker.handle)
            |> actor.start
          w.data
        })
      let initial_state = BossState(workers, work_units, 0, 0, k, [], boss_subj)
      let new_state = assign_work(initial_state)
      actor.continue(new_state)
    }

    WorkerResult(result: valid_starts) -> {
      let updated_result = list.append(state.result, valid_starts)
      let curr_state =
        BossState(
          workers: state.workers,
          work_units: state.work_units,
          requests_sent: state.requests_sent,
          results_received: state.results_received + 1,
          k: state.k,
          result: updated_result,
          boss_subject: state.boss_subject,
        )
      case { curr_state.results_received - curr_state.requests_sent } {
        0 -> {
          list.each(list.sort(curr_state.result, int.compare), fn(res) {
            io.println(int.to_string(res))
          })
          // Tell all workers to stop before stopping the boss
          list.each(curr_state.workers, fn(w) { actor.send(w, Terminate) })
          actor.stop()
        }
        _ -> {
          actor.continue(curr_state)
        }
      }
    }
  }
}

pub fn create_work_units(n: Int, work_unit_size: Int) -> List(#(Int, Int)) {
  let units_reversed = create_work_units_loop(n, work_unit_size, 1, [])
  list.reverse(units_reversed)
}

fn create_work_units_loop(
  n: Int,
  size: Int,
  curr: Int,
  units: List(#(Int, Int)),
) -> List(#(Int, Int)) {
  case curr > n {
    True -> units
    False -> {
      let end_ = case curr + size - 1 > n {
        True -> n
        False -> curr + size - 1
      }
      create_work_units_loop(n, size, end_ + 1, [#(curr, end_), ..units]//Prepend for efficiency
      )
    }
  }
}

pub fn assign_work(state: BossState) -> BossState {
  case state.work_units {
    [] -> state
    _ -> {
      let assignments = list.zip(state.workers, state.work_units)
      list.each(assignments, fn(assignment) {
        actor.send(
          assignment.0,
          AssignRange(
            assignment.1.0,
            assignment.1.1,
            state.k,
            state.boss_subject,
          ),
        )
      })
      let num_assigned = list.length(assignments)
      let remaining_work_units = list.drop(state.work_units, num_assigned)
      assign_work(BossState(
        workers: state.workers,
        work_units: remaining_work_units,
        requests_sent: state.requests_sent + num_assigned,
        results_received: state.results_received,
        k: state.k,
        result: state.result,
        boss_subject: state.boss_subject,
      ))
    }
  }
}
