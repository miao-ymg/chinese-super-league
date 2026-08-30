//
//  String+CaseConversion.swift
//  ChineseSuperLeague
//
//  Created by Sam Miao on 30.08.26.
//

extension String {
    var isCamelCase: Bool {
        return wholeMatch(of: /[a-z][a-zA-Z0-9]*/) != nil
    }

    var camelToUpperSnakeCase: String {
        guard self.isCamelCase else { return self }

        return self
            .replacing(/([a-z0-9])([A-Z])/) { "\($0.1)_\($0.2)" }
            .uppercased()
    }
}
