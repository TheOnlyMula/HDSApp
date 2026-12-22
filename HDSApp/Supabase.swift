//
//  Supabase.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 24/12/2026.
//

import Foundation
import Supabase

let supabase = SupabaseClient(
  supabaseURL: URL(string: "https://uyvidmjscekderwrceen.supabase.co")!,
  supabaseKey: "sb_publishable_dgwFSStrJ84a2b0hfZer5g_VHJsEUgQ",
  options: SupabaseClientOptions(auth: .init(emitLocalSessionAsInitialSession: true))
)
