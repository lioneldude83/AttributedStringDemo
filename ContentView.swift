//
//  ContentView.swift
//  AttributedStringDemo
//
//  Created by Lionel Ng on 4/11/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var notes: [Note]
    @State private var selectedNote: Note?
    
    var body: some View {
        NavigationSplitView {
            ListView(selectedNote: $selectedNote)
                .navigationTitle("Attributed String Demo")
                .toolbar {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button {
                            let newNote = Note()
                            modelContext.insert(newNote)
                            try? modelContext.save()
                        } label: {
                            Label("Add Note", systemImage: "plus")
                        }
                    }
                }
        } detail: {
            if let selectedNote {
                TextEditorView(note: selectedNote)
            } else {
                Text("Select a note.")
            }
        }
    }
}

struct ListView: View {
    @Binding var selectedNote: Note?
    @Query private var notes: [Note]
    @Environment(\.modelContext) private var modelContext
    @State private var editMode = false
    
    private var selection: Binding<Note.ID?> {
        Binding(get: {
            selectedNote?.id
        }, set: { newValue in
            // If edit mode, do not push a selection to allow title to be edited
            guard !editMode else { return }
            if let newValue {
                selectedNote = notes.first(where: { $0.id == newValue })
            } else {
                selectedNote = nil
            }
        })
    }
    
    var body: some View {
        List(selection: selection) {
            ForEach(notes) { note in
                @Bindable var note = note
                if editMode || note.id == selectedNote?.id {
                    TitleField(title: $note.title)
                } else {
                    Text(note.title)
                }
            }
            .onDelete { offsets in
                for index in offsets {
                    let noteToDelete = notes[index]
                    modelContext.delete(noteToDelete)
                    try? modelContext.save()
                    if selectedNote?.id == noteToDelete.id {
                        selectedNote = nil
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem {
                Button(editMode ? "Done" : "Edit") {
                    editMode.toggle()
                }
            }
        }
    }
}

struct TitleField: View {
    @Binding var title: String
    var body: some View {
        TextField("Note title", text: $title)
            .onSubmit {
                if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    title = "Untitled"
                }
            }
            .onDisappear {
                if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    title = "Untitled"
                }
            }
    }
}

struct TextEditorView: View {
    @Bindable var note: Note
    @State private var selection = AttributedTextSelection()
    
    var body: some View {
        VStack(alignment: .leading) {
            TextEditor(text: $note.content, selection: $selection)
                .contentMargins(.horizontal, 16, for: .scrollContent)
        }
        .navigationTitle(note.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ContentView()
}
