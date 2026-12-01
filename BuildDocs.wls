#!/usr/bin/env wolframscript
(* Builds the paclet's Documentation tree one-way from docs/ with the pinned MarkdownToNotebook
   clone in Resources/. Three kinds, one directory each:
     docs/Symbols/<Name>.md    -> Documentation/English/ReferencePages/Symbols/<Name>.nb
     docs/Guides/<Name>.md     -> Documentation/English/Guides/<Name>.nb
     docs/Tutorials/<Name>.md  -> Documentation/English/Tutorials/<Name>.nb
   The paclet is directory-loaded so the Needs["ChernSimons`"] the templates emit resolves while
   the example cells evaluate.
   Usage: BuildDocs.wls                 builds every page whose source is newer than its notebook
          BuildDocs.wls Pairing …       builds the named pages, in whichever kind they live
          BuildDocs.wls --symbols       every symbol page; likewise --guides, --tutorials, in any combination
          BuildDocs.wls --all           everything *)

$pacletDirectory = DirectoryName[ $InputFileName ];

$repository = ParentDirectory[ ParentDirectory[ $pacletDirectory ] ];

$converter = Replace[ Environment[ "CHERNSIMONS_MARKDOWN_CONVERTER" ],
  Except[ _String ] :> FileNameJoin[ { $repository, "Resources", "MarkdownToNotebook", "MarkdownToNotebook.wl" } ] ];

(* the third entry is the "EvaluateSeparator" mode: a reference page resets the evaluation
   context at every heading, which is right when each section reads as a self-contained block; a
   tutorial threads one computation through its sections, so it must not. *)

$kinds = <|
  "Symbols" -> { "Symbols", { "ReferencePages", "Symbols" }, Automatic },
  "Guides" -> { "Guides", { "Guides" }, Automatic },
  "Tutorials" -> { "Tutorials", { "Tutorials" }, None }
|>;

BuildDocs[ arguments_List ] :=
  Module[ { requested, built },
    If[ ! FileExistsQ[ $converter ],
      Print[ "Missing ", $converter, ". Set CHERNSIMONS_MARKDOWN_CONVERTER as described in the paclet README." ]; Exit[ 1 ] ];
    PacletDirectoryLoad[ $pacletDirectory ];
    Needs[ "ChernSimons`" ];
    Get[ $converter ];
    $tutorialTitles = Association[ Map[ page |->
      ("paclet:ChernSimons/tutorial/" <> Last[ page ]) -> Lookup[ PageMetadata[ page ], "Title", Last[ page ] ],
      KindPages[ "Tutorials" ] ] ];
    requested = Requested[ arguments ];
    If[ requested === { },
      If[ arguments === { }, Print[ "Up to date: ", Length @ AllPages[ ], " pages" ]; Exit[ 0 ],
        Print[ "No matching documentation pages: ", arguments ]; Exit[ 1 ] ] ];
    Print[ Length @ requested, " page", If[ Length @ requested === 1, "", "s" ], " to build" ];
    built = Map[ BuildPage, requested ];
    Scan[ kind |-> Print[ "  ", kind, ": ", Length @ FileNames[ "*.nb", TargetDirectory[ kind ] ], " built" ],
      Keys[ $kinds ] ];
    If[ ! AllTrue[ built, TrueQ ], Exit[ 1 ] ]
  ]

Requested[ arguments_List ] :=
  With[ { kinds = Select[ Keys[ $kinds ], kind |-> MemberQ[ arguments, "--" <> ToLowerCase[ kind ] ] ] },
    Which[
      MemberQ[ arguments, "--all" ], AllPages[ ],
      kinds =!= { }, Catenate[ Map[ KindPages, kinds ] ],
      arguments === { }, Select[ AllPages[ ], StaleQ ],
      True, Select[ AllPages[ ], page |-> MemberQ[ arguments, Last[ page ] ] ]
    ]
  ]

AllPages[ ] := Catenate[ Map[ KindPages, Keys[ $kinds ] ] ]

KindPages[ kind_String ] :=
  Map[ name |-> { kind, name }, Sort[ FileBaseName /@ FileNames[ "*.md", SourceDirectory[ kind ] ] ] ]

SourceDirectory[ kind_String ] :=
  FileNameJoin[ { $pacletDirectory, "docs", First @ $kinds[ kind ] } ]

TargetDirectory[ kind_String ] :=
  FileNameJoin[ Prepend[ $kinds[ kind ][[ 2 ]], FileNameJoin[ { $pacletDirectory, "Documentation", "English" } ] ] ]

SourcePath[ { kind_String, name_String } ] :=
  FileNameJoin[ { SourceDirectory[ kind ], name <> ".md" } ]

TargetPath[ { kind_String, name_String } ] :=
  FileNameJoin[ { TargetDirectory[ kind ], name <> ".nb" } ]

StaleQ[ page_List ] := With[ { target = TargetPath[ page ] },
  ! FileExistsQ[ target ] || AnyTrue[ PageSources[ page ], file |-> FileDate[ file ] > FileDate[ target ] ] ]

PageSources[ page_List ] := Prepend[
  If[ First[ page ] === "Symbols", { }, Select[
    Map[ name |-> SourcePath[ { "Tutorials", name } ], asList @ Lookup[ PageMetadata[ page ], "RelatedTutorials", { } ] ],
    FileExistsQ ] ],
  SourcePath[ page ] ]

PageMetadata[ page_List ] := First[ extractFrontmatter[ Import[ SourcePath[ page ], "Text" ] ] ]

BuildPage[ page_List ] :=
  Module[ { target = TargetPath[ page ], notebook },
    notebook = MarkdownToNotebook[ SourcePath[ page ], "Notebook",
      "EvaluateSeparator" -> $kinds[ First @ page ][[ 3 ]] ];
    If[ ! MatchQ[ notebook, _Notebook ] || Export[ target, Polish[ page, notebook ], "NB" ] === $Failed,
      Print[ "  FAILED ", First[ page ], "/", Last[ page ] ]; Return[ False ] ];
    Print[ "  built  ", First[ page ], "/", Last[ page ], " (", Round[ FileByteCount[ target ] / 1024 ], " kB)" ];
    True
  ]

Scan[ kind |-> If[ ! DirectoryQ[ TargetDirectory[ kind ] ],
    CreateDirectory[ TargetDirectory[ kind ], CreateIntermediateDirectories -> True ] ], Keys[ $kinds ] ]

(* two things the converter's templates do not do: inline math is set in the text's own size, as
   the built-in pages set it, not at 0.9 of it; and a guide's Abstract is one cell per paragraph,
   with an image line of the Abstract as a centered picture, where the Guide template joins the
   paragraphs into one cell and drops the image *)
Polish[ page_List, source_Notebook ] :=
  Module[ { notebook = source },
    If[ First[ page ] === "Guides",
      With[ { cells = AbstractCells[ SourcePath[ page ] ] },
        If[ cells =!= { },
          notebook = notebook /. Cell[ _, "GuideAbstract", ___ ] :> Sequence @@ cells ] ] ];
    notebook /. {
      Cell[ BoxData[ boxes_ ], "InlineFormula", before___, FontSize -> _, after___ ] :>
        Cell[ BoxData[ boxes ], "InlineFormula", before, after ],
      TemplateBox[ { Cell[ TextData[ name_String ] ], uri_String }, "RefLinkPlain", opts___ ] /;
          name === FileNameTake[ uri ] && KeyExistsQ[ $tutorialTitles, uri ] :>
        TemplateBox[ { Cell[ TextData[ $tutorialTitles[ uri ] ] ], uri }, "RefLinkPlain", opts ] }
  ]

AbstractCells[ source_String ] :=
  Module[ { text = Import[ source, "Text" ], section, paragraphs },
    section = First[ StringCases[ text, "\n## Abstract\n" ~~ Shortest[ body___ ] ~~ "\n## " :> body ], "" ];
    paragraphs = Select[ StringTrim /@ StringSplit[ section, "\n" ~~ WhitespaceCharacter ... ~~ "\n" ], # =!= "" & ];
    Map[ paragraph |-> If[ imageLineQ[ paragraph ],
        With[ { block = imageBlock[ paragraph ] },
          Cell[ BoxData[ ToBoxes[ Image[ Import[ ExpandFileName @ FileNameJoin[ { DirectoryName[ source ], block[ "Path" ] } ] ], ImageSize -> 520 ] ] ],
            "GuideAbstract", TextAlignment -> Center ] ],
        Cell[ TextData[ inlineTextData[ StringReplace[ paragraph, "\n" -> " " ] ] ], "GuideAbstract" ] ],
      paragraphs ]
  ]

BuildDocs[ Rest[ $ScriptCommandLine ] ]
