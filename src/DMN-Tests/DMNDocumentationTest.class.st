"
I run the examples on the pages of the documentation. An example is a block of code marked `smalltalk`. A comment after an expression is the text of its value, or the class and the message of the error that it signals. The blocks of a page follow each other, as if they were one.

	```smalltalk
	3 + 4. """"7""""
	1 / 0 """"ZeroDivide: """"
	```

A block marked `text` is the string that the code before it gives.

Instance Variables
	code: the code of the page so far, without the statements that signal an error
	failures: an Array for each example with another result than its page says: the page, the text there and the result
"
Class {
	#name : 'DMNDocumentationTest',
	#superclass : 'TestCase',
	#instVars : [
		'code',
		'failures'
	],
	#category : 'DMN-Tests-Documentation',
	#package : 'DMN-Tests',
	#tag : 'Documentation'
}

{ #category : 'private' }
DMNDocumentationTest >> blocksIn: aString [
	"Answer associations from the mark of a block to its lines."

	| parts |
	parts := (aString withLineEndings: String lf) splitOn: '```'.
	^ (2 to: parts size by: 2) collect: [ :index |
			  | block |
			  block := parts at: index.
			  (block copyUpTo: Character lf) -> (block copyAfter: Character lf) ]
]

{ #category : 'private' }
DMNDocumentationTest >> contentsOf: aPage [
	"A reader has the example in the folder of the image."

	^ aPage contents
		  copyReplaceAll: '''ticket.dmn'' asFileReference'
		  with: 'DMNRepository directory / ''docs'' / ''examples'' / ''ticket.dmn'''
]

{ #category : 'private' }
DMNDocumentationTest >> declarations [
	"The variables of an example are not declared in it, as in a playground."

	| names |
	names := (code substrings: ' ' , String lf , String tab) overlappingPairsCollect: [ :first :second |
		         second = ':=' ifTrue: [ first ] ].
	^ '| {1} |' format: { (' ' join: (names copyWithout: nil) asSet) }
]

{ #category : 'private' }
DMNDocumentationTest >> expect: aText on: aPageName [
	"The text of an example is what its value prints. The text of a block is the string itself."

	| value result |
	[ value := OpalCompiler new evaluate: self declarations , code ]
		on: Error
		do: [ :error |
				result := '{1}: {2}' format: {
						          error class name.
						          error messageText }.
				self forgetLastStatement ].
	result ifNil: [ result := value printString ].
	(result = aText or: [ value isString and: [ value withInternalLineEndings trimRight = aText withInternalLineEndings trimRight ] ])
		ifFalse: [
				failures add: {
						aPageName.
						aText.
						result } ]
]

{ #category : 'private' }
DMNDocumentationTest >> forgetLastStatement [
	"In an example, a statement that fails begins on a new line."

	| lines start |
	lines := code trimRight lines.
	start := lines size.
	[ start > 1 and: [ ((lines at: start - 1) trimRight endsWith: '.') not ] ] whileTrue: [ start := start - 1 ].
	code := String lf join: ((lines first: start - 1) copyWith: '')
]

{ #category : 'accessing' }
DMNDocumentationTest >> pages [

	| directory |
	directory := DMNRepository directory.
	^ (directory / 'docs' filesMatching: '*.md') copyWith: directory / 'README.md'
]

{ #category : 'private' }
DMNDocumentationTest >> runBlock: aString on: aPageName [
	"The code for a result is all that was written before its comment."

	| source |
	source := aString readStream.
	[ source atEnd ] whileFalse: [
			| mark |
			mark := nil.
			code := code , (source upToAnyOf: '"''' do: [ :found | mark := found ]).
			mark = $" ifTrue: [ self expect: (self textIn: source) on: aPageName ].
			mark = $' ifTrue: [
					code := '{1}''{2}''' format: {
							        code.
							        (source upTo: $') } ] ]
]

{ #category : 'private' }
DMNDocumentationTest >> runPage: aString named: aPageName [

	code := ''.
	(self blocksIn: aString) do: [ :each |
			each key = 'smalltalk' ifTrue: [
					(code trimRight isEmpty or: [ code trimRight endsWith: '.' ]) ifFalse: [ code := code trimRight , '.' , String lf ].
					self runBlock: each value on: aPageName ].
			each key = 'text' ifTrue: [ self expect: each value on: aPageName ] ]
]

{ #category : 'running' }
DMNDocumentationTest >> setUp [

	super setUp.
	code := ''.
	failures := OrderedCollection new
]

{ #category : 'tests' }
DMNDocumentationTest >> testExamples [

	self assert: self pages size > 5.
	self pages do: [ :each | self runPage: (self contentsOf: each) named: each basename ].
	self assertEmpty: failures
]

{ #category : 'tests' }
DMNDocumentationTest >> testLinesEndAlike [
	"A page with several kinds of line ends is one long line for git."

	self pages do: [ :page | self deny: (page contents includes: Character cr) description: page basename ]
]

{ #category : 'tests' }
DMNDocumentationTest >> testLinks [
	"Every link to a file of the repository leads to one."

	self pages do: [ :page |
			(('\]\([^)#]+' asRegex matchesIn: page contents) collect: [ :each | each allButFirst: 2 ])
				reject: [ :each | each beginsWith: 'http' ]
				thenDo: [ :each | self assert: (page parent resolveString: each) exists description: each , ' in ' , page basename ] ]
]

{ #category : 'tests' }
DMNDocumentationTest >> testResultsAreCompared [

	self
		runPage: '```smalltalk
x := ''a"b''. x size. "3"
x "''a""b''"
```
and
```text
a"b
```
```smalltalk
1 / 0. "ZeroDivide: "
x size + 1. "4"
```'
		named: 'right'.
	self assertEmpty: failures.
	self
		runPage: '```smalltalk
1 + 1 "3"
```'
		named: 'wrong'.
	self assertCollection: failures asArray equals: #( #( 'wrong' '3' '2' ) )
]

{ #category : 'tests' }
DMNDocumentationTest >> testThePageAboutTestsShowsTheTests [

	| page |
	page := self contentsOf: DMNRepository directory / 'docs' / 'tests.md'.
	DMNTicketTest methods do: [ :each |
		self assert: (page includesSubstring: each sourceCode withUnixLineEndings) description: each sourceCode ]
]

{ #category : 'tests' }
DMNDocumentationTest >> testThePageAboutTheSecondEngineHasEveryReason [

	| lines |
	lines := (DMNRepository directory / 'docs' / 'second-engine.md') contents lines
		         select: [ :each | each beginsWith: '- ' ]
		         thenCollect: [ :each | (each allButFirst: 2) copyWithout: $\ ].
	self assertCollection: lines hasSameElements: (DMNJudgeReason all collect: [ :each | each text ])
]

{ #category : 'private' }
DMNDocumentationTest >> textIn: aStream [
	"Answer the rest of a comment. A quote in it is written twice."

	| text |
	text := aStream upTo: $".
	^ (aStream peekFor: $")
		  ifTrue: [
				  '{1}"{2}' format: {
						  text.
						  (self textIn: aStream) } ]
		  ifFalse: [ text ]
]
