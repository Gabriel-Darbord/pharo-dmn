"
I load DMN and the two projects it needs, XMLParser and Decimal:

- `FEEL`: the expression language alone, which needs no XML.
- `Core`: the models and the expression language.
- `Inspector`: this, and the panes that show a run in an inspector.
- `default`: the same as `Inspector`.
- `Tests`: all of this, and the tests.

	Metacello new
		baseline: 'DMN';
		repository: 'github://Gabriel-Darbord/pharo-dmn:main/src';
		load.

The tests read files of the repository. The other groups need the packages only.
"
Class {
	#name : 'BaselineOfDMN',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfDMN',
	#package : 'BaselineOfDMN'
}

{ #category : 'baselines' }
BaselineOfDMN >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec baseline: 'XMLParser' with: [
					spec
						loads: #( 'Core' );
						repository: 'github://pharo-contributions/XML-XMLParser:v3.6.3/src' ].
			spec baseline: 'Decimal' with: [
					spec
						loads: #( 'Core' );
						repository: 'github://Gabriel-Darbord/pharo-decimal:dc578d402545652ed4ae528b7f7909666773143c/src' ].
			spec
				package: 'DMN-FEEL' with: [ spec requires: #( 'Decimal' ) ];
				package: 'DMN' with: [ spec requires: #( 'DMN-FEEL' 'XMLParser' ) ];
				package: 'DMN-Inspector' with: [ spec requires: #( 'DMN' ) ];
				package: 'DMN-Tests' with: [ spec requires: #( 'DMN' 'DMN-Inspector' ) ].
			spec
				group: 'FEEL' with: #( 'DMN-FEEL' );
				group: 'Core' with: #( 'DMN' );
				group: 'Inspector' with: #( 'Core' 'DMN-Inspector' );
				group: 'default' with: #( 'Inspector' );
				group: 'Tests' with: #( 'default' 'DMN-Tests' ) ]
]
