package main

import "core:strings"
import "core:fmt"
import "core:os"

show_help_message :: proc() {
    fmt.println("TODO")
}

parse_args :: proc() -> []string {
    args := os.args[1:]
    if len(args) <= 0 || len(args) > 1 {
        show_help_message()
        return nil
    }
    branchs: []string
    for arg, v in args {
        if strings.has_prefix(arg, "--help") || strings.has_prefix(arg, "-h") {
            show_help_message()
            return nil
        }
        if !strings.has_prefix(arg, "-") {
            res, err := strings.split(arg, ",") 
            branchs = res
            break
        }
        show_help_message()
        break
    }
    return branchs
}

create_process :: proc(cmds: []string) -> os.Process_Desc {
    return os.Process_Desc{
        command = cmds,
        stderr = os.stderr,
        stdout = os.stdout,
        stdin = os.stdin,
    }
}

git_folder_exists :: proc() -> bool {
    return os.is_dir(".git")
}

exec_cmd :: proc(cmd: os.Process_Desc) -> os.Error {
    process, err := os.process_start(cmd)
    if err != nil {
        fmt.println("An error has occured starting the process")
        err = os.process_kill(process)
        fmt.printfln("Error: %s", err)
        return err
    }
    state, error := os.process_wait(process)
    if error != nil {
        fmt.println("An error has occured waiting the process")
        err = os.process_kill(process)
        fmt.printfln("Error: %s", error)
        return error
    }

    if !state.success {
        fmt.println("The command did not execute with success")
    }
    fmt.printfln("Executed system time: %i", state.system_time)
    fmt.printfln("Executed user time: %i", state.user_time)

    return nil
}

main :: proc () {
    branchs := parse_args()
    if branchs == nil {
        return
    }
    fmt.println(branchs)
    if !git_folder_exists() {
        fmt.printfln("There is no .git folder here")
        return
    }
    for branch in branchs {
        fmt.println("==========================")
            cmd := create_process({"git", "checkout", branch})
            exec_cmd(cmd) or_break;

            cmd = create_process({"git", "pull"})
            exec_cmd(cmd) or_break;
        fmt.println("==========================")
    }
}
