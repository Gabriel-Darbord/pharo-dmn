"
I read a pattern and answer a FEELRegex. I signal a FEELFailure for a wrong pattern.

	(FEELRegexParser on: '[a-z]+' flags: '') regex

Instance Variables
	pattern: a String
	position: the index of the next character
	flags: a String
	groupCount: how many groups have started
	openGroups: the numbers of the groups that have no end yet
	depth: how many brackets are open
"
Class {
	#name : 'FEELRegexParser',
	#superclass : 'Object',
	#instVars : [
		'pattern',
		'position',
		'flags',
		'groupCount',
		'openGroups',
		'depth'
	],
	#category : 'DMN-FEEL-Patterns',
	#package : 'DMN-FEEL',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
FEELRegexParser class >> blocks [
	"Answer the blocks of Unicode that a pattern can name, with the first and the last code of each."

	^ #( 'BasicLatin' 16r0 16r7F 'Latin-1Supplement' 16r80 16rFF 'LatinExtended-A' 16r100 16r17F 'LatinExtended-B' 16r180 16r24F
	     'IPAExtensions' 16r250 16r2AF 'SpacingModifierLetters' 16r2B0 16r2FF 'CombiningDiacriticalMarks' 16r300 16r36F 'Greek'
	     16r370 16r3FF 'GreekandCoptic' 16r370 16r3FF 'Cyrillic' 16r400 16r4FF 'CyrillicSupplement' 16r500 16r52F 'Armenian'
	     16r530 16r58F 'Hebrew' 16r590 16r5FF 'Arabic' 16r600 16r6FF 'Syriac' 16r700 16r74F 'Thaana' 16r780 16r7BF 'Devanagari'
	     16r900 16r97F 'Bengali' 16r980 16r9FF 'Gurmukhi' 16rA00 16rA7F 'Gujarati' 16rA80 16rAFF 'Oriya' 16rB00 16rB7F 'Tamil'
	     16rB80 16rBFF 'Telugu' 16rC00 16rC7F 'Kannada' 16rC80 16rCFF 'Malayalam' 16rD00 16rD7F 'Sinhala' 16rD80 16rDFF 'Thai' 16rE00
	     16rE7F 'Lao' 16rE80 16rEFF 'Tibetan' 16rF00 16rFFF 'Myanmar' 16r1000 16r109F 'Georgian' 16r10A0 16r10FF 'HangulJamo'
	     16r1100 16r11FF 'Ethiopic' 16r1200 16r137F 'Cherokee' 16r13A0 16r13FF 'UnifiedCanadianAboriginalSyllabics'
	     16r1400 16r167F 'Ogham' 16r1680 16r169F 'Runic' 16r16A0 16r16FF 'Khmer' 16r1780 16r17FF 'Mongolian' 16r1800 16r18AF 'LatinExtendedAdditional'
	     16r1E00 16r1EFF 'GreekExtended' 16r1F00 16r1FFF 'GeneralPunctuation' 16r2000 16r206F 'SuperscriptsandSubscripts'
	     16r2070 16r209F 'CurrencySymbols' 16r20A0 16r20CF 'CombiningMarksforSymbols' 16r20D0 16r20FF 'LetterlikeSymbols'
	     16r2100 16r214F 'NumberForms' 16r2150 16r218F 'Arrows' 16r2190 16r21FF 'MathematicalOperators' 16r2200 16r22FF 'MiscellaneousTechnical'
	     16r2300 16r23FF 'ControlPictures' 16r2400 16r243F 'OpticalCharacterRecognition' 16r2440 16r245F 'EnclosedAlphanumerics'
	     16r2460 16r24FF 'BoxDrawing' 16r2500 16r257F 'BlockElements' 16r2580 16r259F 'GeometricShapes' 16r25A0 16r25FF 'MiscellaneousSymbols'
	     16r2600 16r26FF 'Dingbats' 16r2700 16r27BF 'BraillePatterns' 16r2800 16r28FF 'CJKSymbolsandPunctuation'
	     16r3000 16r303F 'Hiragana' 16r3040 16r309F 'Katakana' 16r30A0 16r30FF 'Bopomofo' 16r3100 16r312F 'HangulCompatibilityJamo'
	     16r3130 16r318F 'CJKUnifiedIdeographsExtensionA' 16r3400 16r4DBF 'CJKUnifiedIdeographs' 16r4E00 16r9FFF 'YiSyllables'
	     16rA000 16rA48F 'HangulSyllables' 16rAC00 16rD7AF 'PrivateUse' 16rE000 16rF8FF 'CJKCompatibilityIdeographs'
	     16rF900 16rFAFF 'AlphabeticPresentationForms' 16rFB00 16rFB4F 'ArabicPresentationForms-A' 16rFB50 16rFDFF 'CombiningHalfMarks'
	     16rFE20 16rFE2F 'HalfwidthandFullwidthForms' 16rFF00 16rFFEF 'Emoticons' 16r1F600 16r1F64F )
]

{ #category : 'accessing' }
FEELRegexParser class >> categories [
	"Answer each category of Unicode, then the message to Unicode that tests it."

	^ #( 'Lu' #isUppercase: 'Ll' #isLowercase: 'Lt' #isTitlecaseLetter: 'Lm' #isLetterModifier: 'Lo' #isOtherLetter: 'Mn' #isNonspacingMark:
	     'Mc' #isSpacingCombiningMark: 'Me' #isEnclosingMark: 'Nd' #isDecimalDigit: 'Nl' #isLetterNumber: 'No' #isOtherNumber:
	     'Pc' #isConnectorPunctuation: 'Pd' #isDashPunctuation: 'Ps' #isOpenPunctuation: 'Pe' #isClosePunctuation:
	     'Pi' #isInitialQuote: 'Pf' #isFinalQuote: 'Po' #isOtherPunctuation: 'Sm' #isMathSymbol: 'Sc' #isCurrencySymbol:
	     'Sk' #isModifierSymbol: 'So' #isOtherSymbol: 'Zs' #isSpaceSeparator: 'Zl' #isLineSeparator: 'Zp' #isParagraphSeparator:
	     'Cc' #isControlOther: 'Cf' #isFormatOther: 'Co' #isPrivateOther: 'Cs' #isSurrogateOther: )
]

{ #category : 'instance creation' }
FEELRegexParser class >> on: aString flags: anotherString [

	^ self new setPattern: aString flags: anotherString
]

{ #category : 'scanning' }
FEELRegexParser >> accept: aString [

	aString doWithIndex: [ :each :index | (pattern at: position + index - 1 ifAbsent: [ nil ]) = each ifFalse: [ ^ false ] ].
	position := position + aString size.
	^ true
]

{ #category : 'scanning' }
FEELRegexParser >> atEnd [

	^ position > pattern size
]

{ #category : 'private' }
FEELRegexParser >> closeGroup [

	(self accept: ')') ifFalse: [ self fail: 'has a ( without its )' ]
]

{ #category : 'private' }
FEELRegexParser >> dot [

	^ FEELRegexCharacters test: ((flags includes: $s)
			   ifTrue: [ [ :each | true ] ]
			   ifFalse: [ [ :each | each ~= Character lf and: [ each ~= Character cr ] ] ])
]

{ #category : 'private' }
FEELRegexParser >> fail: aString [

	^ FEELFailure signal: ('The pattern {1} {2}' format: {
				   (FEELType shortTextOf: pattern).
				   aString })
]

{ #category : 'private' }
FEELRegexParser >> literal [
	"With the flag q, no sign has a meaning."

	^ FEELRegexSequence new setParts: (pattern collect: [ :each | FEELRegexCharacters character: each ] as: Array)
]

{ #category : 'scanning' }
FEELRegexParser >> next [

	self atEnd ifTrue: [ self fail: 'ends too early' ].
	position := position + 1.
	^ pattern at: position - 1
]

{ #category : 'parsing' }
FEELRegexParser >> parseAtom [

	| character |
	character := self next.
	character = $( ifTrue: [ ^ self parseGroup ].
	character = $[ ifTrue: [ ^ self parseSet ].
	character = $\ ifTrue: [ ^ self parseEscape ].
	character = $. ifTrue: [ ^ self dot ].
	character = $^ ifTrue: [ ^ FEELRegexAnchor new setIsStart: true ].
	character = $$ ifTrue: [ ^ FEELRegexAnchor new setIsStart: false ].
	('?*+{}])' includes: character) ifTrue: [
		self fail: (String streamContents: [ :stream | stream << 'has a ' << character asString << ' in a wrong place' ]) ].
	^ FEELRegexCharacters character: character
]

{ #category : 'parsing' }
FEELRegexParser >> parseChoice [

	| choices |
	depth := depth + 1.
	depth > 100 ifTrue: [ self fail: 'has too many brackets inside of each other' ].
	choices := OrderedCollection with: self parseSequence.
	[ self accept: '|' ] whileTrue: [ choices add: self parseSequence ].
	depth := depth - 1.
	^ choices size = 1
		  ifTrue: [ choices first ]
		  ifFalse: [ FEELRegexChoice new setChoices: choices asArray ]
]

{ #category : 'parsing' }
FEELRegexParser >> parseCountOf: aNode [

	| minimum maximum |
	minimum := self readInteger ifNil: [ self fail: 'needs a number after {' ].
	maximum := (self accept: ',')
		           ifTrue: [ self readInteger ]
		           ifFalse: [ minimum ].
	(self accept: '}') ifFalse: [ self fail: 'needs a } after the number' ].
	(maximum isNotNil and: [ maximum < minimum ]) ifTrue: [ self fail: 'counts down' ].
	^ self repeat: aNode from: minimum to: maximum
]

{ #category : 'parsing' }
FEELRegexParser >> parseEscape [

	self peek ifNotNil: [ :each | (each between: $1 and: $9) ifTrue: [ ^ self parseReference ] ].
	^ FEELRegexCharacters test: self parseEscapedTest
]

{ #category : 'private' }
FEELRegexParser >> parseEscapedCharacter [
	"Answer the one character that the escape stands for, or nil when it stands for a set."

	| index |
	self atEnd ifTrue: [ self fail: 'ends too early' ].
	index := 'nrt\|.?*+(){}-[]^$' indexOf: self next.
	^ index = 0 ifFalse: [
			  index <= 3
				  ifTrue: [
						  {
							  Character lf.
							  Character cr.
							  Character tab } at: index ]
				  ifFalse: [ 'nrt\|.?*+(){}-[]^$' at: index ] ]
]

{ #category : 'parsing' }
FEELRegexParser >> parseEscapedTest [
	"Answer a block that tests a character, for what stands after a backslash."

	| character test |
	character := self next.
	character = $n ifTrue: [ ^ self testFor: Character lf ].
	character = $r ifTrue: [ ^ self testFor: Character cr ].
	character = $t ifTrue: [ ^ self testFor: Character tab ].
	('\|.?*+(){}-[]^$' includes: character) ifTrue: [ ^ self testFor: character ].
	(character = $p or: [ character = $P ])
		ifTrue: [ test := self parseProperty ]
		ifFalse: [ test := self testForClass: character asLowercase ].
	^ character isUppercase
		  ifTrue: [ [ :each | (test value: each) not ] ]
		  ifFalse: [ test ]
]

{ #category : 'parsing' }
FEELRegexParser >> parseGroup [

	| part number |
	(self accept: '?:') ifTrue: [
			part := self parseChoice.
			self closeGroup.
			^ part ].
	self peek = $? ifTrue: [ self fail: 'has a (? that XPath does not know' ].
	number := groupCount := groupCount + 1.
	openGroups add: number.
	part := self parseChoice.
	self closeGroup.
	openGroups remove: number.
	^ FEELRegexGroup new setPart: part number: number
]

{ #category : 'parsing' }
FEELRegexParser >> parsePiece [

	| atom |
	atom := self parseAtom.
	(self accept: '?') ifTrue: [ ^ self repeat: atom from: 0 to: 1 ].
	(self accept: '*') ifTrue: [ ^ self repeat: atom from: 0 to: nil ].
	(self accept: '+') ifTrue: [ ^ self repeat: atom from: 1 to: nil ].
	^ (self accept: '{')
		  ifTrue: [ self parseCountOf: atom ]
		  ifFalse: [ atom ]
]

{ #category : 'parsing' }
FEELRegexParser >> parseProperty [
	"Read the name of a category or of a block, such as {Lu} or {IsBasicLatin}."

	| name |
	(self accept: '{') ifFalse: [ self fail: 'needs a { after \p' ].
	name := String streamContents: [ :stream | [ self peek = $} ] whileFalse: [ stream nextPut: self next ] ].
	self next.
	^ (name beginsWith: 'Is')
		  ifTrue: [ self testForBlock: (name allButFirst: 2) ]
		  ifFalse: [ self testForCategory: name ]
]

{ #category : 'parsing' }
FEELRegexParser >> parseReference [
	"Take as many digits as make the number of a group that is closed."

	| number |
	number := self next digitValue.
	[ self atEnd not and: [ self peek isDigit and: [ number * 10 + self peek digitValue <= groupCount ] ] ] whileTrue: [
		number := number * 10 + self next digitValue ].
	(number > groupCount or: [ openGroups includes: number ]) ifTrue: [ self fail: 'refers to a group that does not stand before' ].
	^ FEELRegexReference new setNumber: number
]

{ #category : 'parsing' }
FEELRegexParser >> parseSequence [

	| parts |
	parts := OrderedCollection new.
	[ self atEnd or: [ '|)' includes: self peek ] ] whileFalse: [ parts add: self parsePiece ].
	^ FEELRegexSequence new setParts: parts asArray
]

{ #category : 'parsing' }
FEELRegexParser >> parseSet [
	"Read what stands between [ and ], with a set to take away at the end, as in [a-z-[aeiou]]."

	| tests isNegated excluded |
	tests := OrderedCollection new.
	isNegated := self accept: '^'.
	[
		tests add: self parseSetPart.
		(self accept: '-[')
			ifTrue: [
					excluded := self parseSet.
					self peek = $] ifFalse: [ self fail: 'has a part after the set to take away' ].
					false ]
			ifFalse: [ self peek ~= $] ] ] whileTrue.
	self next.
	^ FEELRegexCharacters tests: tests asArray isNegated: isNegated excluded: excluded
]

{ #category : 'parsing' }
FEELRegexParser >> parseSetPart [
	"Read one character, a range such as a-z, or an escape."

	| first last start |
	start := position.
	first := self next.
	('[]' includes: first) ifTrue: [ self fail: 'has a square bracket in a wrong place' ].
	first = $\ ifTrue: [
			first := self parseEscapedCharacter ifNil: [
					         position := start + 1.
					         ^ self parseEscapedTest ] ].
	(self peek = $- and: [ ('[]' includes: (pattern at: position + 1 ifAbsent: [ self fail: 'ends too early' ])) not ]) ifFalse: [
		^ self testFor: first ].
	self next.
	last := self next.
	last = $\ ifTrue: [ last := self parseEscapedCharacter ifNil: [ self fail: 'has a range without an end' ] ].
	last < first ifTrue: [ self fail: 'has a range that goes down' ].
	^ [ :each | each between: first and: last ]
]

{ #category : 'private' }
FEELRegexParser >> patternWithoutSpace [
	"With the flag x, white space does not count, except inside of a set."

	| level |
	level := 0.
	^ String streamContents: [ :stream |
			  pattern doWithIndex: [ :each :index |
					  | isEscaped |
					  isEscaped := index > 1 and: [ (pattern at: index - 1) = $\ and: [ (index > 2 and: [ (pattern at: index - 2) = $\ ]) not ] ].
					  isEscaped ifFalse: [
							  each = $[ ifTrue: [ level := level + 1 ].
							  each = $] ifTrue: [ level := level - 1 max: 0 ] ].
					  (level = 0 and: [ #( 9 10 13 32 ) includes: each codePoint ]) ifFalse: [ stream nextPut: each ] ] ]
]

{ #category : 'scanning' }
FEELRegexParser >> peek [

	^ pattern at: position ifAbsent: [ nil ]
]

{ #category : 'scanning' }
FEELRegexParser >> readInteger [
	"Answer nil when no digit stands here."

	| start |
	start := position.
	[ self atEnd not and: [ self peek between: $0 and: $9 ] ] whileTrue: [ position := position + 1 ].
	position - start > 9 ifTrue: [ self fail: 'has a number that is too large' ].
	^ position = start ifFalse: [ (pattern copyFrom: start to: position - 1) asInteger ]
]

{ #category : 'parsing' }
FEELRegexParser >> regex [

	| root |
	(flags allSatisfy: [ :each | 'smixq' includes: each ]) ifFalse: [ self fail: 'has flags that XPath does not know' ].
	(flags includes: $q)
		ifTrue: [ root := self literal ]
		ifFalse: [
				(flags includes: $x) ifTrue: [ pattern := self patternWithoutSpace ].
				root := self parseChoice.
				self atEnd ifFalse: [ self fail: 'has a bracket that nothing opens' ] ].
	^ FEELRegex new setRoot: root groupCount: groupCount flags: flags
]

{ #category : 'private' }
FEELRegexParser >> repeat: aNode from: minimum to: maximum [

	^ FEELRegexRepeat new
		  setPart: aNode
		  minimum: minimum
		  maximum: maximum
		  isLazy: (self accept: '?')
]

{ #category : 'initialization' }
FEELRegexParser >> setPattern: aString flags: anotherString [

	flags := anotherString.
	pattern := aString.
	position := 1.
	depth := 0.
	groupCount := 0.
	openGroups := Set new
]

{ #category : 'private' }
FEELRegexParser >> testFor: aCharacter [

	^ [ :each | each = aCharacter ]
]

{ #category : 'private' }
FEELRegexParser >> testForBlock: aName [

	| blocks |
	blocks := self class blocks.
	1 to: blocks size by: 3 do: [ :index |
		(blocks at: index) = aName ifTrue: [ ^ [ :each | each codePoint between: (blocks at: index + 1) and: (blocks at: index + 2) ] ] ].
	^ self fail: (String streamContents: [ :stream | stream << 'names the block ' << aName << ', which I do not know' ])
]

{ #category : 'private' }
FEELRegexParser >> testForCategory: aName [
	"One letter stands for all categories that start with it."

	| selectors |
	selectors := OrderedCollection new.
	self class categories pairsDo: [ :name :selector |
		(name = aName or: [ aName size = 1 and: [ name first = aName first ] ]) ifTrue: [ selectors add: selector ] ].
	selectors ifEmpty: [
		self fail: (String streamContents: [ :stream | stream << 'names the category ' << aName << ', which Unicode does not have' ]) ].
	^ [ :each | selectors anySatisfy: [ :selector | Unicode perform: selector with: each ] ]
]

{ #category : 'private' }
FEELRegexParser >> testForClass: letter [
	"A word, \w, is all but punctuation, separators and the category of others."

	| others |
	letter = $s ifTrue: [ ^ [ :each | #( 9 10 13 32 ) includes: each codePoint ] ].
	letter = $d ifTrue: [ ^ [ :each | Unicode isDecimalDigit: each ] ].
	letter = $w ifTrue: [
			others := #( 'P' 'Z' 'C' ) collect: [ :each | self testForCategory: each ].
			^ [ :each | others noneSatisfy: [ :test | test value: each ] ] ].
	letter = $i ifTrue: [ ^ [ :each | each = $: or: [ FEELNames isStart: each ] ] ].
	letter = $c ifTrue: [ ^ [ :each | ('.-:' includes: each) or: [ FEELNames isPart: each ] ] ].
	^ self fail: (String streamContents: [ :stream | stream << 'has a \' << letter asString << ' that XPath does not know' ])
]
