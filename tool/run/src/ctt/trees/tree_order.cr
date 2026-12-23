module Ctt::Trees
  class TreeOrder
    @chains = Hash(Node, Array(Node)).new.compare_by_identity
    @places = Hash(Node, Hash(Node, Int32)).new.compare_by_identity

    def sort(nodes : Array(Node)) : Array(Node)
      nodes.sort! { |left, right| compare(left, right) }
    end

    def compare(left : Node, right : Node) : Int32
      return 0 if left.same?(right)

      shared = left.owner
      return place(shared, left) <=> place(shared, right) if shared && shared.same?(right.owner)

      lefts, rights = chain(left), chain(right)
      depth = Math.min(lefts.size, rights.size)
      split = (0...depth).find { |at| !lefts[at].same?(rights[at]) } || return lefts.size <=> rights.size
      return left.index <=> right.index if split == 0

      owner = lefts[split - 1]
      place(owner, lefts[split]) <=> place(owner, rights[split])
    end

    private def chain(node : Node) : Array(Node)
      @chains[node] ||= begin
        held = [node]
        while owner = held.last.owner
          held << owner
        end

        held.reverse!
      end
    end

    private def place(owner : Node, child : Node) : Int32
      places = @places[owner] ||= owner.children.each_with_index.to_h { |held, at| {held, at} }.compare_by_identity

      places[child]? || child.index
    end
  end
end
